import UIKit

final class StarMapView: UIView {
  var onSector: ((Int) -> Void)?
  private let lanes = CAShapeLayer()
  private let jumpLanes = CAShapeLayer()
  private let selectedLanes = CAShapeLayer()
  private let systems = SpaceMap.systems.map { SystemPanel(system: $0) }
  private var buttons: [UIButton] = []
  private let panelHeight: CGFloat = 3.40
  private var selection: Int?
  private var available: Set<Int> = []

  override init(frame: CGRect) {
    super.init(frame: frame)
    for system in systems { addSubview(system) }
    for (shape, colour, width) in [
      (lanes, GameAppearance.muted.withAlphaComponent(0.34), 1.0),
      (jumpLanes, GameAppearance.accent.withAlphaComponent(0.58), 1.4),
      (selectedLanes, GameAppearance.accent, 2.5),
    ] {
      shape.fillColor = nil
      shape.strokeColor = colour.cgColor
      shape.lineWidth = width
      layer.addSublayer(shape)
    }
    jumpLanes.lineDashPattern = [4, 4]

    buttons = SpaceMap.sectors.map { sector in
      let button = UIButton(type: .system)
      button.accessibilityIdentifier = "sector-\(sector.id)"
      button.tintColor = .white
      button.titleLabel?.font = .monospacedDigitSystemFont(ofSize: 12, weight: .semibold)
      button.titleLabel?.numberOfLines = 2
      button.titleLabel?.textAlignment = .center
      button.layer.borderWidth = 1
      button.addAction(
        UIAction { [weak self] _ in self?.onSector?(sector.id) }, for: .touchUpInside)
      addSubview(button)
      return button
    }
  }

  required init?(coder: NSCoder) { fatalError("Use init(frame:)") }

  func render(_ game: GameState, available: Set<Int>, selection: Int?) {
    self.selection = selection
    self.available = available
    for sector in SpaceMap.sectors {
      let id = sector.id
      let territory = game.territories[id]
      let button = buttons[id]
      let highlighted = available.contains(id) || selection == id
      let colour = GameAppearance.colour(for: territory.owner)
      button.isEnabled = available.contains(id)
      button.isSelected = selection == id
      button.setTitle(
        "\(sector.name)\n\(territory.ships == 0 ? "·" : String(territory.ships))", for: .normal)
      button.setTitleColor(.white, for: .normal)
      button.setTitleColor(.white.withAlphaComponent(0.74), for: .disabled)
      button.backgroundColor = colour.withAlphaComponent(territory.owner == nil ? 0.11 : 0.27)
        .resolvedColor(with: traitCollection)
      button.layer.borderColor =
        (selection == id ? UIColor.white : colour).withAlphaComponent(highlighted ? 1 : 0.50)
        .cgColor
      button.layer.borderWidth = highlighted ? 2 : 1
      button.accessibilityLabel = "\(SpaceMap.systems[sector.system].name) \(sector.name)"
      button.accessibilityValue = "\(game.name(of: territory.owner)), \(territory.ships) ships"
    }
    setNeedsLayout()
  }

  func height(for width: CGFloat) -> CGFloat {
    let lastRow = CGFloat((systems.count - 1) / 2)
    return step(for: width) * (lastRow * SpaceMap.systemRowSpacing + panelHeight) + 4
  }

  private func step(for width: CGFloat) -> CGFloat {
    min(width / 6.66, 105)
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    let unit = step(for: bounds.width)
    let left = (bounds.width - unit * 6.66) / 2
    let tile = floor(unit * 0.83)
    var centres: [CGPoint] = []

    for index in systems.indices {
      systems[index].frame = CGRect(
        x: left + unit * (0.13 + CGFloat(index % 2) * 3.4),
        y: unit * CGFloat(index / 2) * SpaceMap.systemRowSpacing + 2,
        width: unit * 3.12,
        height: unit * panelHeight
      )
    }

    for sector in SpaceMap.sectors {
      let centre = CGPoint(x: left + unit * (sector.x + 0.60), y: unit * (sector.y + 0.89))
      centres.append(centre)
      let button = buttons[sector.id]
      button.frame = CGRect(
        x: centre.x - tile / 2, y: centre.y - tile / 2, width: tile, height: tile)
      button.layer.cornerRadius = tile / 2
    }

    let local = UIBezierPath()
    let jumps = UIBezierPath()
    let active = UIBezierPath()
    for lane in SpaceMap.lanes {
      let isJump = SpaceMap.sectors[lane.from].system != SpaceMap.sectors[lane.to].system
      let path = isJump ? jumps : local
      path.move(to: centres[lane.from])
      path.addLine(to: centres[lane.to])
      if (lane.from == selection && available.contains(lane.to))
        || (lane.to == selection && available.contains(lane.from))
      {
        active.move(to: centres[lane.from])
        active.addLine(to: centres[lane.to])
      }
    }
    for shape in [lanes, jumpLanes, selectedLanes] {
      shape.frame = bounds
    }
    lanes.path = local.cgPath
    jumpLanes.path = jumps.cgPath
    selectedLanes.path = active.cgPath
  }
}

private final class SystemPanel: UIView {
  init(system: StarSystem) {
    super.init(frame: .zero)
    backgroundColor = GameAppearance.panel
    layer.cornerRadius = 14
    layer.borderWidth = 1
    layer.borderColor = UIColor.white.withAlphaComponent(0.11).cgColor
    clipsToBounds = true

    let image = UIImageView(image: UIImage(named: system.image))
    image.contentMode = .scaleAspectFill
    image.alpha = 0.22
    let label = GameAppearance.label(.caption1, colour: GameAppearance.muted)
    label.text = "\(system.name)   +\(system.bonus)"
    label.textAlignment = .center
    label.font = .systemFont(ofSize: 12, weight: .semibold)

    for child in [image, label] {
      child.translatesAutoresizingMaskIntoConstraints = false
      addSubview(child)
    }
    NSLayoutConstraint.activate([
      image.topAnchor.constraint(equalTo: topAnchor),
      image.bottomAnchor.constraint(equalTo: bottomAnchor),
      image.leadingAnchor.constraint(equalTo: leadingAnchor),
      image.trailingAnchor.constraint(equalTo: trailingAnchor),
      label.topAnchor.constraint(equalTo: topAnchor, constant: 5),
      label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
      label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
    ])
  }

  required init?(coder: NSCoder) { fatalError("Use init(system:)") }
}
