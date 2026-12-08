import UIKit

final class ParentViewController: UIViewController {
  private var game: GameState
  private let map = StarMapView(frame: .zero)
  private let fleet = GameAppearance.label(.caption1)
  private let phase = GameAppearance.label(.title2)
  private let prompt = GameAppearance.label(.subheadline, colour: GameAppearance.muted)
  private let battleResult = GameAppearance.label(.caption1, colour: GameAppearance.muted)
  private let actions = GameAppearance.stack(spacing: 6)
  private var mapHeight: NSLayoutConstraint?
  private var mapScroll: UIScrollView?
  private var source: Int?
  private var computerScheduled = false
  private var awaitingHandoff = false

  init(game: GameState) {
    self.game = game
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) { fatalError("Use init(game:)") }

  override func viewDidLoad() {
    super.viewDidLoad()
    title = game.solo ? "Single Player" : "Local Multiplayer"
    navigationItem.rightBarButtonItems = [
      UIBarButtonItem(title: "Rules", style: .plain, target: self, action: #selector(showRules)),
      UIBarButtonItem(title: "Fleets", style: .plain, target: self, action: #selector(showFleets)),
    ]
    view.backgroundColor = GameAppearance.background
    fleet.font = .preferredFont(forTextStyle: .caption1)
    phase.font = .preferredFont(forTextStyle: .title2)
    battleResult.accessibilityIdentifier = "battle-result"
    map.onSector = { [weak self] index in self?.tapSector(index) }

    let header = GameAppearance.stack([fleet, phase, prompt], spacing: 4)
    let footer = GameAppearance.stack([battleResult, actions], spacing: 6)
    view.addSubview(header)
    view.addSubview(footer)
    let scroll = GameAppearance.scroll(map, into: view, inset: 8)
    scroll.accessibilityIdentifier = "star-map"
    scroll.alwaysBounceVertical = true
    mapScroll = scroll
    let guide = view.safeAreaLayoutGuide
    let height = map.heightAnchor.constraint(equalToConstant: 520)
    mapHeight = height
    NSLayoutConstraint.activate([
      header.topAnchor.constraint(equalTo: guide.topAnchor, constant: 4),
      header.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
      header.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
      scroll.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 4),
      scroll.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
      scroll.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
      scroll.bottomAnchor.constraint(equalTo: footer.topAnchor, constant: -4),
      scroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 64),
      footer.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
      footer.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
      footer.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -4),
      height,
    ])
    render()
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    if let scroll = mapScroll, scroll.bounds.width > 16 {
      mapHeight?.constant = map.height(for: scroll.bounds.width - 16)
    }
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    scheduleComputer()
  }

  @objc private func showRules() {
    present(GameRulesViewController.navigation(), animated: true)
  }

  @objc private func showFleets() {
    var fleets = game.players.indices.map { player in
      let sectors = game.territoryCount(for: player)
      let systems = game.controlledSystems(for: player).count
      return
        "\(game.name(of: player)) · \(GameAppearance.colourName(for: player)) · \(sectors) sectors, \(systems) systems"
    }
    if game.players.count == 2 {
      fleets.append("Neutral · Silver · \(game.territoryCount(for: GameState.neutral)) sectors")
    }
    let alert = UIAlertController(
      title: "Fleets", message: fleets.joined(separator: "\n"), preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "Done", style: .cancel))
    present(alert, animated: true)
  }

  private var isComputerAction: Bool {
    game.stage == .defending
      ? game.isComputerDefending : game.isComputerTurn && game.stage != .finished
  }

  private func availableSectors() -> Set<Int> {
    guard !isComputerAction, !awaitingHandoff else { return [] }
    if let source {
      let targets =
        game.stage == .attacking
        ? game.attackTargets(from: source) : game.fortifyTargets(from: source)
      return Set(targets + [source])
    }
    return Set(
      game.territories.indices.filter { index in
        switch game.stage {
        case .attacking: return !game.attackTargets(from: index).isEmpty
        case .fortifying: return !game.fortifyTargets(from: index).isEmpty
        default: return game.maxPlacement(at: index) > 0
        }
      })
  }

  private func tapSector(_ index: Int) {
    guard availableSectors().contains(index) else { return }
    switch game.stage {
    case .claiming, .setupDeploy, .setupNeutral:
      apply { $0.placeShips(at: index) }
    case .reinforcing, .bonusDeploy:
      let max = game.maxPlacement(at: index)
      if max == 1 {
        apply { $0.placeShips(at: index) }
      } else {
        chooseNumber(
          title: "Deploy to \(SpaceMap.sectors[index].name)", range: 1...max,
          maximumLabel: "Deploy All", verb: "Deploy"
        ) { [weak self] count in
          self?.apply { $0.placeShips(at: index, count: count) }
        }
      }
    case .attacking, .fortifying:
      guard let origin = source else {
        source = index
        render()
        return
      }
      if index == origin {
        source = nil
        render()
      } else if game.stage == .attacking {
        chooseAttackDice(from: origin, to: index)
      } else {
        let max = game.territories[origin].ships - 1
        chooseNumber(
          title: "Fortify \(SpaceMap.sectors[index].name)", range: 1...max,
          maximumLabel: "Move All Spare Ships", verb: "Move"
        ) { [weak self] count in
          self?.apply { $0.fortify(from: origin, to: index, count: count) }
        }
      }
    default:
      break
    }
  }

  private func chooseAttackDice(from origin: Int, to target: Int) {
    let max = game.maxAttackDice(from: origin)
    guard max > 0 else { return }
    if max == 1 {
      apply { $0.declareAttack(from: origin, to: target, dice: 1) }
      return
    }
    let alert = UIAlertController(
      title: "Attack \(SpaceMap.sectors[target].name)",
      message: "Choose how many dice to roll from \(SpaceMap.sectors[origin].name).",
      preferredStyle: .alert
    )
    for count in 1...max {
      alert.addAction(
        UIAlertAction(title: diceLabel(count), style: .default) { [weak self] _ in
          self?.apply { $0.declareAttack(from: origin, to: target, dice: count) }
        })
    }
    alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
    present(alert, animated: true)
  }

  private func chooseNumber(
    title: String, range: ClosedRange<Int>, maximumLabel: String, verb: String,
    completion: @escaping (Int) -> Void
  ) {
    if range.lowerBound == range.upperBound {
      completion(range.lowerBound)
      return
    }
    let picker = ShipCountViewController(
      title: title, range: range, maximumLabel: maximumLabel, verb: verb, completion: completion
    )
    let navigation = UINavigationController(rootViewController: picker)
    navigation.modalPresentationStyle = .formSheet
    navigation.preferredContentSize = CGSize(width: 430, height: 380)
    present(navigation, animated: true)
  }

  private func apply(_ change: (inout GameState) -> Bool) {
    let previousTurn = game.turn
    guard change(&game) else { return }
    awaitingHandoff = !game.solo && previousTurn > 0 && game.turn != previousTurn
    source = nil
    GameStore.save(game)
    render()
    scheduleComputer()
  }

  private func scheduleComputer() {
    guard !computerScheduled, isComputerAction, viewIfLoaded?.window != nil else { return }
    computerScheduled = true
    let delay = game.stage == .defending && game.isComputerTurn ? 0.45 : 0.22
    DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
      guard let self else { return }
      self.computerScheduled = false
      guard self.isComputerAction, self.viewIfLoaded?.window != nil else { return }
      if self.presentedViewController is UIAlertController {
        self.scheduleComputer()
        return
      }
      guard self.presentedViewController == nil else { return }
      if self.game.stage == .defending {
        self.apply { $0.defend(dice: $0.maxDefenceDice) }
      } else {
        self.apply {
          ComputerStrategy.playSetupStep(game: &$0) || ComputerStrategy.playTurnStep(game: &$0)
        }
      }
    }
  }

  private func render() {
    let player = game.currentPlayer
    let round = game.turn > 0 ? "  ·  Turn \(game.turn)" : ""
    fleet.text =
      "\(game.players[player].name)  ·  \(game.territoryCount(for: player)) sectors\(round)"
    fleet.textColor = GameAppearance.colour(for: player)
    battleResult.text = battleText()
    battleResult.isHidden = battleResult.text == nil

    for item in actions.arrangedSubviews {
      actions.removeArrangedSubview(item)
      item.removeFromSuperview()
    }
    if awaitingHandoff {
      phase.text = "Pass the device"
      prompt.text = "\(game.name(of: player)), get ready to reinforce your fleet."
      addButton("Ready") {
        $0.awaitingHandoff = false
        $0.render()
      }
    } else {
      renderStage()
    }
    if isComputerAction {
      prompt.text = "\(game.stage == .defending ? "Computer is defending" : "Computer is playing")…"
      if game.turn == 0 { addQuickSetup() }
    }
    map.render(game, available: availableSectors(), selection: source ?? game.pendingAttack?.from)
  }

  private func renderStage() {
    switch game.stage {
    case .claiming:
      phase.text = "Claim sectors"
      prompt.text = "Choose an unclaimed sector for your first ship."
      if !isComputerAction { addQuickSetup() }
    case .setupDeploy:
      phase.text = "Build your fleet"
      prompt.text =
        "Place \(game.setupQuota) on your sectors. Reserve: \(game.setupReserves[game.currentPlayer])."
      if !isComputerAction { addQuickSetup() }
    case .setupNeutral:
      phase.text = "Place a neutral ship"
      prompt.text = "Choose a neutral sector to strengthen its defences."
      if !isComputerAction { addQuickSetup() }
    case .reinforcing, .bonusDeploy:
      phase.text = "Reinforce"
      prompt.text =
        game.mustTrade
        ? "Trade a set before deploying."
        : "\(game.reinforcements) ships to deploy on your sectors."
      if !isComputerAction && game.stage == .reinforcing { addCardsButton(primary: game.mustTrade) }
    case .attacking:
      phase.text = "Attack"
      prompt.text =
        source.map { "Choose an enemy sector linked to \(SpaceMap.sectors[$0].name)." }
        ?? "Choose a fleet with spare ships and an enemy neighbour."
      if !isComputerAction {
        addRow([
          button("Cards · \(game.hand.count)", primary: false, action: { $0.showCards() }),
          button(
            "Finish Attacks", action: { controller in controller.apply { $0.finishAttacks() } }),
        ])
      }
    case .defending:
      phase.text = "Defend"
      if let attack = game.pendingAttack {
        let defender = game.name(of: game.defendingPlayer)
        prompt.text =
          "\(defender), defend \(SpaceMap.sectors[attack.to].name). The attack rolls \(diceLabel(attack.dice))."
      }
      if !isComputerAction && game.maxDefenceDice > 0 {
        addRow(
          (1...game.maxDefenceDice).map { count in
            button("Defend with \(diceLabel(count))") { controller in
              controller.apply { $0.defend(dice: count) }
            }
          })
      }
    case .occupying:
      phase.text = "Secure your capture"
      if let range = game.occupationRange, let attack = game.pendingAttack {
        prompt.text = "Choose how many ships stay in \(SpaceMap.sectors[attack.to].name)."
        if !isComputerAction {
          addButton(range.lowerBound == range.upperBound ? "Confirm Capture" : "Move Ships") {
            controller in
            controller.chooseNumber(
              title: "Occupy \(SpaceMap.sectors[attack.to].name)", range: range,
              maximumLabel: "Move All Spare Ships", verb: "Move"
            ) { [weak controller] count in
              controller?.apply { $0.finishOccupation(total: count) }
            }
          }
          if range.lowerBound != range.upperBound {
            addButton("Keep \(range.lowerBound) in Captured Sector", primary: false) { controller in
              controller.apply { $0.finishOccupation(total: range.lowerBound) }
            }
          }
        }
      }
    case .forcedTrade:
      phase.text = "Trade captured cards"
      prompt.text = "Your fleet inherited cards. Trade sets until you hold four or fewer."
      if !isComputerAction { addCardsButton(primary: true) }
    case .fortifying:
      phase.text = "Fortify"
      prompt.text =
        source.map { "Choose a friendly sector linked to \(SpaceMap.sectors[$0].name)." }
        ?? "Make one move between linked friendly sectors, or end your turn."
      if !isComputerAction {
        addRow([
          button("Cards · \(game.hand.count)", primary: false, action: { $0.showCards() }),
          button("End Turn", action: { controller in controller.apply { $0.finishTurn() } }),
        ])
      }
    case .finished:
      phase.text = "\(game.name(of: game.winner)) won"
      prompt.text =
        game.solo && game.winner == 0
        ? "You defeated the opposing fleet." : "The opposing fleets have been eliminated."
      addButton("Main Menu") { $0.navigationController?.popToRootViewController(animated: true) }
    }
  }

  private func battleText() -> String? {
    if game.earnedCard != nil {
      return "Card earned · Open Cards to view it."
    }
    guard let result = game.lastBattle else { return nil }
    let attack = result.attackRolls.map(String.init).joined(separator: " ")
    let defence = result.defenceRolls.map(String.init).joined(separator: " ")
    let route =
      "\(SpaceMap.sectors[result.attack.from].name) → \(SpaceMap.sectors[result.attack.to].name)"
    return
      "\(route)   ⚄ \(attack) vs \(defence)\nShips lost  ·  Attack \(result.attackerLosses) / Defence \(result.defenderLosses)"
  }

  private func addQuickSetup() {
    addButton("Quick Setup", primary: false) { controller in
      let alert = UIAlertController(
        title: "Finish setup automatically?",
        message:
          "Every fleet will place its remaining starting ships and the first turn will begin.",
        preferredStyle: .alert
      )
      alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
      alert.addAction(
        UIAlertAction(title: "Complete Setup", style: .default) { [weak controller] _ in
          controller?.apply {
            ComputerStrategy.completeSetup(game: &$0)
            return true
          }
        })
      controller.present(alert, animated: true)
    }
  }

  private func addCardsButton(primary: Bool) {
    addButton("Cards · \(game.hand.count)", primary: primary) { $0.showCards() }
  }

  private func showCards() {
    let hand = CardHandViewController(game: game) { [weak self] cards, bonus in
      self?.apply { $0.trade(cards, bonusSector: bonus) }
    }
    let navigation = UINavigationController(rootViewController: hand)
    navigation.modalPresentationStyle = .fullScreen
    present(navigation, animated: true)
  }

  private func addButton(
    _ title: String, primary: Bool = true, action: @escaping (ParentViewController) -> Void
  ) {
    actions.addArrangedSubview(button(title, primary: primary, action: action))
  }

  private func button(
    _ title: String, primary: Bool = true, action: @escaping (ParentViewController) -> Void
  ) -> UIButton {
    GameAppearance.button(title, primary: primary) { [weak self] in
      if let self { action(self) }
    }
  }

  private func addRow(_ buttons: [UIButton]) {
    let row = UIStackView(arrangedSubviews: buttons)
    row.axis = .horizontal
    row.distribution = .fillEqually
    row.spacing = 8
    actions.addArrangedSubview(row)
  }

  private func diceLabel(_ count: Int) -> String {
    count == 1 ? "1 die" : "\(count) dice"
  }
}
