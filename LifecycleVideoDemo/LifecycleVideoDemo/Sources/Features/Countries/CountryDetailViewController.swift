import UIKit

// MARK: - CountryDetailViewController
// Presented as a sheet from CountriesViewController and FavoritesViewController.
// LIFECYCLE DEMO — all methods print to Xcode console only.

final class CountryDetailViewController: BaseViewController {

    private let country: Country

    // MARK: UI

    private let scrollView  = UIScrollView()
    private let contentView = UIView()

    private let flagImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        iv.backgroundColor = .secondarySystemFill
        iv.layer.cornerRadius = 12
        iv.layer.borderWidth = 0.5
        iv.layer.borderColor = UIColor.separator.cgColor
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 30, weight: .bold)
        l.numberOfLines = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let officialLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 14)
        l.textColor = .secondaryLabel
        l.numberOfLines = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let statsCard: UIView = {
        let v = UIView()
        v.backgroundColor = .secondarySystemGroupedBackground
        v.layer.cornerRadius = 16
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let statsStack: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = 0
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private lazy var favouriteButton: UIButton = {
        var cfg = UIButton.Configuration.filled()
        cfg.cornerStyle = .large
        cfg.baseBackgroundColor = AppStyle.tintColor
        let btn = UIButton(configuration: cfg)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(favouriteTapped), for: .touchUpInside)
        return btn
    }()

    // MARK: Init

    init(country: Country) {
        self.country = country
        super.init(nibName: nil, bundle: nil)
        // init BaseViewController tarafından loglandı
    }

    required init?(coder: NSCoder) { fatalError() }

    deinit { /* base class deinit loglar */ }

    // MARK: Lifecycle
    // init, awakeFromNib, loadView, viewDidLoad, viewWillAppear, viewDidAppear,
    // viewWillDisappear, viewDidDisappear, deinit — BaseViewController tarafından otomatik loglanır.

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = country.commonName

        // Örnek: modal sunumdaysa "kapat" butonu göster; push ise back butonu yeterlidir.
        if isPresentedModally {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                barButtonSystemItem: .close, target: self, action: #selector(closeTapped))
        }

        setupLayout()
        populate()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Örnek: ekrana her dönüşte UI state'i güncelle (favori durumu değişmiş olabilir).
        updateFavouriteButton()
    }

    // MARK: Layout

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        view.addSubview(scrollView)

        statsCard.addSubview(statsStack)
        [flagImageView, nameLabel, officialLabel, statsCard, favouriteButton].forEach { contentView.addSubview($0) }

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            flagImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            flagImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            flagImageView.widthAnchor.constraint(equalToConstant: 180),
            flagImageView.heightAnchor.constraint(equalToConstant: 110),

            nameLabel.topAnchor.constraint(equalTo: flagImageView.bottomAnchor, constant: 20),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            officialLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            officialLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            officialLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),

            statsCard.topAnchor.constraint(equalTo: officialLabel.bottomAnchor, constant: 24),
            statsCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            statsCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            statsStack.topAnchor.constraint(equalTo: statsCard.topAnchor),
            statsStack.leadingAnchor.constraint(equalTo: statsCard.leadingAnchor),
            statsStack.trailingAnchor.constraint(equalTo: statsCard.trailingAnchor),
            statsStack.bottomAnchor.constraint(equalTo: statsCard.bottomAnchor),

            favouriteButton.topAnchor.constraint(equalTo: statsCard.bottomAnchor, constant: 24),
            favouriteButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            favouriteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            favouriteButton.heightAnchor.constraint(equalToConstant: 52),
            favouriteButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -36),
        ])
    }

    private func populate() {
        flagImageView.setRemoteImage(url: country.flagPNG)
        nameLabel.text    = country.commonName
        officialLabel.text = country.officialName != country.commonName ? country.officialName : nil

        let rows: [(String, String, String)] = [
            ("🏛", "Başkent",  country.capitalText.isEmpty ? "—" : country.capitalText),
            ("🌍", "Bölge",    country.subregion.isEmpty ? country.region : "\(country.region) / \(country.subregion)"),
            ("👥", "Nüfus",   country.populationFormatted),
            ("📐", "Yüzölçümü", country.areaFormatted),
            ("🗣", "Diller",  country.languages.isEmpty ? "—" : country.languages.joined(separator: ", ")),
        ]

        for (i, (icon, title, value)) in rows.enumerated() {
            let row = StatRow()
            row.configure(icon: icon, title: title, value: value, showSeparator: i < rows.count - 1)
            statsStack.addArrangedSubview(row)
        }

        updateFavouriteButton()
    }

    private func updateFavouriteButton() {
        let isFav = FavoritesStore.shared.isFavourite(country: country.cca2)
        var cfg = favouriteButton.configuration ?? .filled()
        cfg.title = isFav ? "Favorilerden Çıkar" : "Favorilere Ekle"
        cfg.image = UIImage(systemName: isFav ? "heart.slash.fill" : "heart.fill")
        cfg.imagePadding = 8
        cfg.baseBackgroundColor = isFav ? .systemGray : AppStyle.tintColor
        favouriteButton.configuration = cfg
    }

    // MARK: Actions

    @objc private func favouriteTapped() {
        FavoritesStore.shared.toggle(country)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        updateFavouriteButton()
    }

    @objc private func closeTapped() {
        if isPresentedModally {
            navigationController?.dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    private var isPresentedModally: Bool {
        if let nav = navigationController, nav.presentingViewController != nil { return true }
        return presentingViewController != nil
    }
}

// MARK: - StatRow

private final class StatRow: UIView {
    private let iconLabel  = UILabel()
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let separator  = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        iconLabel.font = .systemFont(ofSize: 18)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .systemFont(ofSize: 14)
        titleLabel.textColor = .secondaryLabel
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        valueLabel.font = .systemFont(ofSize: 14, weight: .medium)
        valueLabel.numberOfLines = 0
        valueLabel.textAlignment = .right
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        separator.backgroundColor = .separator
        separator.translatesAutoresizingMaskIntoConstraints = false

        [iconLabel, titleLabel, valueLabel, separator].forEach { addSubview($0) }
        NSLayoutConstraint.activate([
            iconLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            iconLabel.widthAnchor.constraint(equalToConstant: 28),

            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 8),

            valueLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            valueLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8),
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),

            heightAnchor.constraint(greaterThanOrEqualToConstant: 52),

            separator.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 52),
            separator.trailingAnchor.constraint(equalTo: trailingAnchor),
            separator.bottomAnchor.constraint(equalTo: bottomAnchor),
            separator.heightAnchor.constraint(equalToConstant: 0.5),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(icon: String, title: String, value: String, showSeparator: Bool) {
        iconLabel.text  = icon
        titleLabel.text = title
        valueLabel.text = value
        separator.isHidden = !showSeparator
    }
}
