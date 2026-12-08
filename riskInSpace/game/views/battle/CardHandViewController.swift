import UIKit

final class CardHandViewController: UITableViewController {
  private let game: GameState
  private var selected: Set<Int> = []
  private let onTrade: ([Int], Int?) -> Void
  private lazy var trade = UIBarButtonItem(
    title: "Trade", style: .done, target: self, action: #selector(tradeTapped))

  init(game: GameState, onTrade: @escaping ([Int], Int?) -> Void) {
    self.game = game
    self.onTrade = onTrade
    super.init(style: .insetGrouped)
  }

  required init?(coder: NSCoder) { fatalError("Use init(game:onTrade:)") }

  override func viewDidLoad() {
    super.viewDidLoad()
    title = "\(game.players[game.currentPlayer].name) · Cards"
    tableView.backgroundColor = GameAppearance.background
    tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Card")
    navigationItem.leftBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .done, target: self, action: #selector(close)
    )
    if game.canTrade {
      trade.isEnabled = false
      navigationItem.rightBarButtonItem = trade
    }
  }

  static func name(of card: Int) -> String {
    guard SpaceMap.sectors.indices.contains(card) else { return ShipClass.wild.rawValue }
    let sector = SpaceMap.sectors[card]
    return "\(ShipClass.cardClass(card).rawValue) · \(sector.name)"
  }

  override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    game.hand.count
  }

  override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String?
  {
    if game.hand.isEmpty { return "Capture a sector to earn a card." }
    if game.canTrade {
      let instruction =
        game.mustTrade
        ? "A set is required before you deploy."
        : "Select 3 matching or different classes, or any 2 with a Wild."
      return "\(instruction) Next set: +\(game.tradeValue) ships."
    }
    return "You can trade sets at the start of your turn."
  }

  override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
    -> UITableViewCell
  {
    let card = game.hand[indexPath.row]
    let cell = tableView.dequeueReusableCell(withIdentifier: "Card", for: indexPath)
    var content = UIListContentConfiguration.subtitleCell()
    content.text = Self.name(of: card)
    if SpaceMap.sectors.indices.contains(card) {
      let sector = SpaceMap.sectors[card]
      let system = SpaceMap.systems[sector.system].name
      content.secondaryText =
        game.territories[card].owner == game.currentPlayer ? "\(system) · Your sector" : system
    }
    cell.contentConfiguration = content
    cell.accessoryType = selected.contains(card) ? .checkmark : .none
    cell.selectionStyle = game.canTrade ? .default : .none
    return cell
  }

  override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath, animated: true)
    guard game.canTrade else { return }
    let card = game.hand[indexPath.row]
    if selected.contains(card) {
      selected.remove(card)
    } else if selected.count < 3 {
      selected.insert(card)
    }
    tableView.reloadRows(at: [indexPath], with: .none)
    trade.isEnabled = GameState.isCardSet(Array(selected))
  }

  @objc private func close() {
    dismiss(animated: true)
  }

  @objc private func tradeTapped() {
    let cards = game.hand.filter(selected.contains)
    let eligible = game.ownedBonusSectors(for: cards)
    if eligible.count <= 1 {
      submit(cards, bonus: eligible.first)
      return
    }

    let alert = UIAlertController(
      title: "Place two bonus ships",
      message: "Choose one owned sector from this set.",
      preferredStyle: .alert
    )
    for id in eligible {
      let sector = SpaceMap.sectors[id]
      alert.addAction(
        UIAlertAction(title: sector.name, style: .default) { [weak self] _ in
          self?.submit(cards, bonus: id)
        })
    }
    alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
    present(alert, animated: true)
  }

  private func submit(_ cards: [Int], bonus: Int?) {
    onTrade(cards, bonus)
    dismiss(animated: true)
  }
}
