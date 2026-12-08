import UIKit

final class NewGameViewController: UIViewController {
  private lazy var resume = GameAppearance.button("Continue Game") { [weak self] in
    guard let self, let saved = GameStore.load() else { return }
    self.navigationController?.pushViewController(ParentViewController(game: saved), animated: true)
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    navigationItem.backButtonDisplayMode = .minimal
    title = "Risk in Space"
    navigationItem.largeTitleDisplayMode = .never
    navigationController?.navigationBar.tintColor = GameAppearance.accent
    let art = UIImageView(image: UIImage(named: "neptune"))
    art.contentMode = .scaleAspectFill
    art.clipsToBounds = true
    art.layer.cornerRadius = 20
    art.heightAnchor.constraint(equalToConstant: 230).isActive = true

    let headline = GameAppearance.label(.largeTitle)
    headline.text = "Risk in Space"
    headline.font = .preferredFont(forTextStyle: .largeTitle).withTraits(.traitBold)

    let description = GameAppearance.label(.body, colour: GameAppearance.muted)
    description.text =
      "Command a fleet across six star systems. Capture sectors and outlast the other fleets."
    let fresh = GameAppearance.button("New Game", primary: false) { [weak self] in
      self?.navigationController?.pushViewController(
        GameModeSelectionViewController(), animated: true)
    }
    let rules = GameAppearance.button("How to Play", primary: false) { [weak self] in
      self?.present(GameRulesViewController.navigation(), animated: true)
    }
    let stack = GameAppearance.stack(
      [art, headline, description, resume, fresh, rules], spacing: 14)
    stack.setCustomSpacing(24, after: description)
    GameAppearance.menu(stack, in: view)
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    resume.isHidden = GameStore.load() == nil
  }
}

extension UIFont {
  fileprivate func withTraits(_ traits: UIFontDescriptor.SymbolicTraits) -> UIFont {
    guard let descriptor = fontDescriptor.withSymbolicTraits(traits) else { return self }
    return UIFont(descriptor: descriptor, size: pointSize)
  }
}
