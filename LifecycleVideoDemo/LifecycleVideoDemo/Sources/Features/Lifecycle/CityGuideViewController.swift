import UIKit

// MARK: - CityGuideViewController
// Tab 4 — Şehir Rehberi
//
// Bu ekran "şehir tanıtım" temalıdır ama lifecycle'ı gözlemlemek için de güzel bir alan sağlar:
// - Push ile detay aç → `viewWillDisappear/viewDidDisappear` sırasını gör
// - Modal ile detay aç → farklı presentation davranışlarını gör

final class CityGuideViewController: BaseViewController {

    // MARK: Data

    private let featured: Destination = Destination.popular.first(where: { $0.slug == "istanbul" })
        ?? Destination.popular.first!

    // MARK: UI

    private let scrollView = UIScrollView()

    private let stackView: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = 16
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private let visibleSecondsLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 12, weight: .semibold)
        l.textColor = .secondaryLabel
        l.numberOfLines = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    // MARK: Timer (lifecycle demo)

    private var visibleSince: Date?
    private var visibleTimer: Timer?

    // MARK: Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Şehir Rehberi"
        view.backgroundColor = .systemGroupedBackground
        setupUI()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // Örnek: ekran tam göründüğünde "periyodik iş" başlatmak (timer).
        visibleSince = Date()
        startVisibleTimerIfNeeded()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        // Örnek: ekrandan çıkarken timer'ı durdurmak.
        stopVisibleTimerIfNeeded()
    }

    deinit {
        // Örnek: deinit'te cleanup.
        stopVisibleTimerIfNeeded()
    }

    // MARK: Setup

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(stackView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 24),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40),
        ])

        addCard(
            icon: "🏙️",
            title: "Bugünün Şehri: \(featured.name)",
            body: """
            Kısa tanıtım:
            \(featured.name), kıtaları birleştiren tarihi ve kültürüyle dünyanın en özel şehirlerinden biridir.

            Bu ekranda aşağıdaki butonlarla bir detaya gidip geri gelerek:
            init → loadView → viewDidLoad → viewWillAppear → viewDidAppear
            → viewWillDisappear → viewDidDisappear → deinit
            sırasını Xcode Console'da izleyebilirsin.
            """
        )

        let actionsCard = makeActionsCard()
        stackView.addArrangedSubview(actionsCard)

        addCard(
            icon: "⏱️",
            title: "Ekranda Kalma Süresi",
            body: "Bu label, `viewDidAppear`'da başlayan timer ile güncellenir; `viewWillDisappear`'da durur."
        )

        let labelCard = makeInfoCardView(title: "Süre", bodyView: visibleSecondsLabel)
        stackView.addArrangedSubview(labelCard)
    }

    private func makeActionsCard() -> UIView {
        let body = UIStackView()
        body.axis = .vertical
        body.spacing = 12
        body.translatesAutoresizingMaskIntoConstraints = false

        var pushCfg = UIButton.Configuration.filled()
        pushCfg.title = "Detayı Push ile Aç"
        pushCfg.image = UIImage(systemName: "arrow.right.circle.fill")
        pushCfg.imagePadding = 8
        pushCfg.cornerStyle = .large
        pushCfg.baseBackgroundColor = AppStyle.tintColor
        let pushBtn = UIButton(configuration: pushCfg)
        pushBtn.addTarget(self, action: #selector(openDetailPush), for: .touchUpInside)

        var modalCfg = UIButton.Configuration.tinted()
        modalCfg.title = "Detayı Modal ile Aç"
        modalCfg.image = UIImage(systemName: "rectangle.portrait.and.arrow.right")
        modalCfg.imagePadding = 8
        modalCfg.cornerStyle = .large
        modalCfg.baseForegroundColor = AppStyle.tintColor
        let modalBtn = UIButton(configuration: modalCfg)
        modalBtn.addTarget(self, action: #selector(openDetailModal), for: .touchUpInside)

        body.addArrangedSubview(pushBtn)
        body.addArrangedSubview(modalBtn)

        return makeInfoCardView(
            title: "Lifecycle Senaryoları",
            bodyView: body,
            icon: "🧪"
        )
    }

    private func makeInfoCardView(title: String, bodyView: UIView, icon: String? = nil) -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 14
        card.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = icon.map { "\($0)  \(title)" } ?? title
        titleLabel.font = .systemFont(ofSize: 15, weight: .bold)
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(titleLabel)
        card.addSubview(bodyView)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            bodyView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            bodyView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            bodyView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            bodyView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
        ])

        return card
    }

    private func addCard(icon: String, title: String, body: String) {
        let bodyLabel = UILabel()
        bodyLabel.text = body
        bodyLabel.font = .systemFont(ofSize: 13)
        bodyLabel.textColor = .secondaryLabel
        bodyLabel.numberOfLines = 0
        bodyLabel.translatesAutoresizingMaskIntoConstraints = false

        let card = makeInfoCardView(title: title, bodyView: bodyLabel, icon: icon)
        stackView.addArrangedSubview(card)
    }

    // MARK: Actions

    @objc private func openDetailPush() {
        // Örnek: navigation push — geri gelince viewWillAppear/viewDidAppear tekrar tetiklenir.
        let vc = DestinationDetailViewController(destination: featured)
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func openDetailModal() {
        // Örnek: modal presentation — sheet detent/grabber gibi UI'lar ayarlanabilir.
        let vc = DestinationDetailViewController(destination: featured)
        let nav = UINavigationController(rootViewController: vc)
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 24
        }
        present(nav, animated: true)
    }

    // MARK: Timer

    private func startVisibleTimerIfNeeded() {
        guard visibleTimer == nil else { return }
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            let seconds = Int(Date().timeIntervalSince(self.visibleSince ?? Date()))
            self.visibleSecondsLabel.text = "Bu ekranda: \(seconds) sn"
        }
        RunLoop.main.add(t, forMode: .common)
        visibleTimer = t
    }

    private func stopVisibleTimerIfNeeded() {
        visibleTimer?.invalidate()
        visibleTimer = nil
        visibleSince = nil
    }
}

