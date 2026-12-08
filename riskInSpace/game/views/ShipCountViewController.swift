import UIKit

final class ShipCountViewController: UIViewController {
  private let range: ClosedRange<Int>
  private let maximumLabel: String
  private let verb: String
  private let completion: (Int) -> Void
  private let amount = GameAppearance.label(.title1)
  private let slider = UISlider()
  private let stepper = UIStepper()

  init(
    title: String, range: ClosedRange<Int>, maximumLabel: String, verb: String,
    completion: @escaping (Int) -> Void
  ) {
    self.range = range
    self.maximumLabel = maximumLabel
    self.verb = verb
    self.completion = completion
    super.init(nibName: nil, bundle: nil)
    self.title = title
  }

  required init?(coder: NSCoder) {
    fatalError("Use init(title:range:maximumLabel:verb:completion:)")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    navigationItem.leftBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .cancel, target: self, action: #selector(cancel)
    )
    amount.textAlignment = .center
    slider.minimumValue = Float(range.lowerBound)
    slider.maximumValue = Float(range.upperBound)
    slider.accessibilityLabel = "Number of ships"
    stepper.minimumValue = Double(range.lowerBound)
    stepper.maximumValue = Double(range.upperBound)
    stepper.accessibilityLabel = "Adjust number of ships"
    slider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
    stepper.addTarget(self, action: #selector(stepperChanged), for: .valueChanged)
    setCount(range.lowerBound)

    let quantity = UIStackView(arrangedSubviews: [slider, stepper])
    quantity.alignment = .center
    quantity.spacing = 14
    let confirm = GameAppearance.button(verb) { [weak self] in
      guard let self else { return }
      finish(Int(stepper.value))
    }
    let maximum = GameAppearance.button(maximumLabel, primary: false) { [weak self] in
      guard let self else { return }
      finish(range.upperBound)
    }

    GameAppearance.menu(
      GameAppearance.stack([amount, quantity, confirm, maximum], spacing: 16), in: view)
  }

  @objc private func sliderChanged() {
    setCount(Int(slider.value.rounded()))
  }

  @objc private func stepperChanged() {
    setCount(Int(stepper.value))
  }

  private func setCount(_ proposed: Int) {
    let count = max(range.lowerBound, min(range.upperBound, proposed))
    stepper.value = Double(count)
    slider.value = Float(count)
    slider.accessibilityValue = String(count)
    amount.text = count == 1 ? "1 ship" : "\(count) ships"
  }

  @objc private func cancel() {
    dismiss(animated: true)
  }

  private func finish(_ count: Int) {
    dismiss(animated: true) { [completion] in completion(count) }
  }
}
