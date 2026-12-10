import SwiftUI
import UIKit

/// Day 3: SwiftUI inside UIKit (UIHostingController as a child view controller),
/// plus UIKit controls reading and writing the same @Observable store.
final class DashboardViewController: UIViewController {
    private let store: TransactionStore
    private let addButton = UIButton(type: .system)
    private let countLabel = UILabel()

    init(store: TransactionStore) {
        self.store = store
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        // 1. Host the SwiftUI header
        let host = UIHostingController(rootView: BalanceHeader(store: store))
        addChild(host)                                    // tell the PARENT about the child
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)

        // 2. UIKit controls
        addButton.setTitle("Add random", for: .normal)
        addButton.addTarget(self, action: #selector(addRandom), for: .touchUpInside)
        countLabel.font = .preferredFont(forTextStyle: .footnote)
        countLabel.textColor = .secondaryLabel

        [addButton, countLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        NSLayoutConstraint.activate([
            host.view.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            addButton.topAnchor.constraint(equalTo: host.view.bottomAnchor, constant: 12),
            addButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            countLabel.topAnchor.constraint(equalTo: addButton.bottomAnchor, constant: 12),
            countLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])

        host.didMove(toParent: self)                      // tell the CHILD it is attached
        observeCount()
    }

    @objc private func addRandom() {
        let amount = Double.random(in: -500...500).rounded()
        store.add(Transaction(title: "Random", amount: amount))
    }

    /// SwiftUI observes @Observable for free; UIKit must opt in.
    /// onChange fires once and before the change, so hop to the next run loop and re-register.
    private func observeCount() {
        withObservationTracking {
            countLabel.text = "Items: \(store.items.count)"
        } onChange: { [weak self] in
            DispatchQueue.main.async { self?.observeCount() }
        }
    }
}

/// Lets SwiftUI show the UIKit controller.
struct DashboardUIKitView: UIViewControllerRepresentable {
    let store: TransactionStore

    func makeUIViewController(context: Context) -> DashboardViewController {
        DashboardViewController(store: store)
    }

    func updateUIViewController(_ uiViewController: DashboardViewController, context: Context) {}
}
