import UIKit

enum GameAppearance {
  static let background = UIColor(red: 0.035, green: 0.055, blue: 0.10, alpha: 1)
  static let panel = UIColor(red: 0.085, green: 0.12, blue: 0.19, alpha: 1)
  static let accent = UIColor(red: 0.51, green: 0.93, blue: 0.95, alpha: 1)
  static let muted = UIColor(red: 0.68, green: 0.75, blue: 0.84, alpha: 1)
  private static let fleetColours: [UIColor] = [
    UIColor(red: 1, green: 0.64, blue: 0.30, alpha: 1),
    UIColor(red: 0.42, green: 0.73, blue: 1, alpha: 1),
    UIColor(red: 0.61, green: 0.86, blue: 0.43, alpha: 1),
    UIColor(red: 0.84, green: 0.65, blue: 1, alpha: 1),
    UIColor(red: 1, green: 0.53, blue: 0.70, alpha: 1),
    UIColor(red: 0.99, green: 0.87, blue: 0.42, alpha: 1),
  ]

  static func colour(for owner: Int?) -> UIColor {
    guard let owner else { return accent }
    return owner == GameState.neutral ? muted : fleetColours[owner]
  }

  static func colourName(for owner: Int) -> String {
    ["Orange", "Blue", "Green", "Purple", "Pink", "Gold"][owner]
  }

  static func label(_ style: UIFont.TextStyle, colour: UIColor = .white) -> UILabel {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: style)
    label.textColor = colour
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    return label
  }

  static func button(_ title: String, primary: Bool = true, action: @escaping () -> Void)
    -> UIButton
  {
    var configuration: UIButton.Configuration = primary ? .filled() : .tinted()
    configuration.title = title
    configuration.baseBackgroundColor = primary ? accent : panel
    configuration.baseForegroundColor = primary ? background : accent
    configuration.cornerStyle = .medium
    let button = UIButton(configuration: configuration, primaryAction: UIAction { _ in action() })
    button.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
    return button
  }

  static func stack(_ views: [UIView] = [], spacing: CGFloat = 10) -> UIStackView {
    let stack = UIStackView(arrangedSubviews: views)
    stack.axis = .vertical
    stack.spacing = spacing
    stack.translatesAutoresizingMaskIntoConstraints = false
    return stack
  }

  static func scroll(_ content: UIView, into parent: UIView, inset: CGFloat = 16) -> UIScrollView {
    let scroll = UIScrollView()
    scroll.translatesAutoresizingMaskIntoConstraints = false
    scroll.keyboardDismissMode = .interactive
    parent.addSubview(scroll)
    scroll.addSubview(content)
    content.translatesAutoresizingMaskIntoConstraints = false
    let guide = scroll.contentLayoutGuide
    NSLayoutConstraint.activate([
      content.topAnchor.constraint(equalTo: guide.topAnchor, constant: inset),
      content.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: inset),
      content.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -inset),
      content.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -inset),
      content.widthAnchor.constraint(
        equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -2 * inset),
    ])
    return scroll
  }

  static func menu(_ content: UIView, in parent: UIView) {
    parent.backgroundColor = background
    let guide = parent.safeAreaLayoutGuide
    let scroll = self.scroll(content, into: parent, inset: 24)
    NSLayoutConstraint.activate([
      scroll.topAnchor.constraint(equalTo: guide.topAnchor),
      scroll.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
      scroll.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
      scroll.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
    ])
  }
}
