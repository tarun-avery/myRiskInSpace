import UIKit

final class GameModeSelectionViewController: UIViewController {
  private let countPicker = GameAppearance.stack(spacing: 8)

  override func viewDidLoad() {
    super.viewDidLoad()
    navigationItem.backButtonDisplayMode = .minimal
    title = "New Game"
    let label = GameAppearance.label(.title1)
    label.text = "Choose a fleet mode"
    let solo = GameAppearance.button("Single Player") { [weak self] in
      self?.start(playerCount: 2, solo: true)
    }
    let local = GameAppearance.button("Local Multiplayer", primary: false) { [weak self] in
      guard let self else { return }
      self.countPicker.isHidden.toggle()
      if !self.countPicker.isHidden {
        UIAccessibility.post(
          notification: .layoutChanged, argument: self.countPicker.arrangedSubviews.first)
      }
    }
    for count in 2...6 {
      let button = GameAppearance.button("\(count) players", primary: false) { [weak self] in
        self?.start(playerCount: count, solo: false)
      }
      countPicker.addArrangedSubview(button)
    }
    countPicker.isHidden = true
    GameAppearance.menu(
      GameAppearance.stack([label, solo, local, countPicker], spacing: 16), in: view)
  }

  private func start(playerCount: Int, solo: Bool) {
    if let existing = GameStore.load(), existing.stage != .finished {
      let alert = UIAlertController(
        title: "Replace your saved match?",
        message: "Starting a new match will replace your current match.",
        preferredStyle: .alert
      )
      alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
      alert.addAction(
        UIAlertAction(title: "Start New Match", style: .destructive) { [weak self] _ in
          self?.openMatch(playerCount: playerCount, solo: solo)
        })
      present(alert, animated: true)
    } else {
      openMatch(playerCount: playerCount, solo: solo)
    }
  }

  private func openMatch(playerCount: Int, solo: Bool) {
    let match = GameState(playerCount: playerCount, solo: solo)
    GameStore.save(match)
    navigationController?.pushViewController(ParentViewController(game: match), animated: true)
  }
}

final class GameRulesViewController: UIViewController {
  static func navigation() -> UINavigationController {
    let navigation = UINavigationController(rootViewController: GameRulesViewController())
    navigation.modalPresentationStyle = .fullScreen
    return navigation
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    title = "How to play"
    navigationItem.rightBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .done, target: self, action: #selector(close)
    )

    let sections = [
      (
        "Win the match",
        "Capture every opposing fleet’s sectors. In a two-player match, neutral sectors can remain on the board."
      ),
      (
        "Setup",
        "With three or more fleets, take turns claiming one sector until the map is full, then place your remaining starting ships. In a two-player match, sectors are dealt equally to both fleets and the neutrals. Take turns placing two of your ships and one neutral ship."
      ),
      (
        "Reinforce",
        "Receive one ship per three sectors you own, rounded down, with a minimum of three. Add the bonus shown for each star system you completely control. Deploy to any of your sectors."
      ),
      (
        "Attack",
        "Choose one of your sectors with at least two ships, then an enemy sector linked by a jump lane. Roll one to three dice and leave one ship behind. The defender rolls one or two dice, up to their ship count. Compare the highest dice, then the next pair. Each losing die costs a ship and the defender wins ties."
      ),
      (
        "Capture",
        "When the enemy sector is empty, move in at least as many ships as your last roll used. You can attack again, change targets or finish attacking. In two-player games the other player defends neutral sectors."
      ),
      (
        "Cards",
        "Capture at least one sector to draw one card when you finish attacking. At the start of your turn you can trade three of a class, three different classes or two cards with a Wild. You must trade if you start with at least five cards. Trade values increase across the match. One owned sector from the set can receive two bonus ships once per turn."
      ),
      (
        "Elimination",
        "When you take an opponent’s last sector, collect their cards. If you now have six or more, trade down to four or fewer and deploy the ships before continuing the attack."
      ),
      (
        "Fortify",
        "You may move ships once between two adjacent sectors you own. Leave one behind. Moving ships, or choosing End Turn, passes play to the next surviving fleet."
      ),
    ]
    let stack = GameAppearance.stack(spacing: 14)
    for (heading, body) in sections {
      let label = GameAppearance.label(.headline, colour: GameAppearance.accent)
      label.text = heading
      label.accessibilityTraits.insert(.header)
      let text = GameAppearance.label(.body)
      text.text = body
      stack.addArrangedSubview(GameAppearance.stack([label, text], spacing: 4))
    }
    GameAppearance.menu(stack, in: view)
  }

  @objc private func close() {
    dismiss(animated: true)
  }
}
