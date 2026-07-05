//
//  ViewController.swift
//  inclino
//
//  View layer: renders inclinometer state and forwards user actions.
//  User-facing text and colors come from InclinometerPresenter.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet private weak var readingsLabel: UILabel!
    @IBOutlet private weak var statusLabel: UILabel!

    private let viewModel: ViewModel
    private var defaultReadingColor: UIColor!
    private var defaultStatusColor: UIColor!

    /// Programmatic entry point for tests that inject a custom view model.
    init(viewModel: ViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    /// Storyboard entry point; dependencies come from the composition root.
    required init?(coder: NSCoder) {
        self.viewModel = AppComposition.makeViewModel()
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        readingsLabel.accessibilityIdentifier = "readingsLabel"
        statusLabel.accessibilityIdentifier = "statusLabel"
        defaultReadingColor = readingsLabel.textColor
        defaultStatusColor = statusLabel.textColor
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
        configureGestures()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.start()
        render(viewModel.state)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        viewModel.stop()
    }

    private func configureGestures() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleCalibrationTap))
        readingsLabel.isUserInteractionEnabled = true
        readingsLabel.addGestureRecognizer(tap)

        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleCalibrationReset))
        longPress.minimumPressDuration = 0.5
        readingsLabel.addGestureRecognizer(longPress)
    }

    @objc private func handleCalibrationTap() {
        viewModel.advanceCalibration()
    }

    @objc private func handleCalibrationReset(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        viewModel.resetCalibration()
    }

    private func render(_ state: InclinometerState) {
        readingsLabel.text = InclinometerPresenter.angleText(for: state)
        statusLabel.text = InclinometerPresenter.statusMessage(for: state)

        if InclinometerPresenter.showsErrorStyle(for: state) {
            readingsLabel.textColor = .systemRed
            statusLabel.textColor = .systemRed
        } else {
            readingsLabel.textColor = defaultReadingColor
            statusLabel.textColor = defaultStatusColor
        }
    }
}
