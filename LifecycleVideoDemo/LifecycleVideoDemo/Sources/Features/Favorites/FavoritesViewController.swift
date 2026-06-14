import UIKit

final class FavoritesViewController: BaseViewController {
  
  private enum Section: Int, CaseIterable {
    case destinations, countries
    var title: String {
      switch self { case .destinations: return "🏙 Şehirler"; case .countries: return "🏳 Ülkeler" }
    }
  }
  
  private var refreshTimer: Timer?
  
  private lazy var tableView: UITableView = {
    let tv = UITableView(frame: .zero, style: .insetGrouped)
    tv.register(DestFavCell.self,    forCellReuseIdentifier: DestFavCell.reuseID)
    tv.register(CountryFavCell.self, forCellReuseIdentifier: CountryFavCell.reuseID)
    tv.delegate   = self
    tv.dataSource = self
    tv.rowHeight  = 76
    tv.translatesAutoresizingMaskIntoConstraints = false
    return tv
  }()
  
  private lazy var emptyView: UIView = {
    let v = UIView()
    v.isHidden = true
    v.translatesAutoresizingMaskIntoConstraints = false
    
    let img = UIImageView(image: UIImage(systemName: "globe.desk"))
    img.tintColor = AppStyle.tintColor.withAlphaComponent(0.4)
    img.contentMode = .scaleAspectFit
    img.translatesAutoresizingMaskIntoConstraints = false
    
    let title = UILabel()
    title.text = "Henüz favori yok"
    title.font = .systemFont(ofSize: 20, weight: .bold)
    title.textAlignment = .center
    title.translatesAutoresizingMaskIntoConstraints = false
    
    let sub = UILabel()
    sub.text = "Keşfet sekmesinde şehir kartlarındaki ❤️ simgesine\ndokun, ülkeleri de favorine ekleyebilirsin."
    sub.font = .preferredFont(forTextStyle: .subheadline)
    sub.textColor = .secondaryLabel
    sub.numberOfLines = 0
    sub.textAlignment = .center
    sub.translatesAutoresizingMaskIntoConstraints = false
    
    var cfg = UIButton.Configuration.filled()
    cfg.title = "Keşfet'e Git"
    cfg.image = UIImage(systemName: "globe.europe.africa")
    cfg.imagePadding = 8
    cfg.cornerStyle = .large
    cfg.baseBackgroundColor = AppStyle.tintColor
    let btn = UIButton(configuration: cfg)
    btn.translatesAutoresizingMaskIntoConstraints = false
    btn.addTarget(self, action: #selector(goToDiscover), for: .touchUpInside)
    
    let stack = UIStackView(arrangedSubviews: [img, title, sub, btn])
    stack.axis = .vertical
    stack.spacing = 14
    stack.alignment = .center
    stack.translatesAutoresizingMaskIntoConstraints = false
    v.addSubview(stack)
    
    NSLayoutConstraint.activate([
      img.heightAnchor.constraint(equalToConstant: 72),
      stack.centerXAnchor.constraint(equalTo: v.centerXAnchor),
      stack.centerYAnchor.constraint(equalTo: v.centerYAnchor, constant: -20),
      stack.leadingAnchor.constraint(greaterThanOrEqualTo: v.leadingAnchor, constant: 40),
      stack.trailingAnchor.constraint(lessThanOrEqualTo: v.trailingAnchor, constant: -40),
    ])
    return v
  }()
  
  override func viewDidLoad() {
    super.viewDidLoad()
    title = "Favoriler"
    view.backgroundColor = .systemGroupedBackground
    
    view.addSubview(tableView)
    view.addSubview(emptyView)
    NSLayoutConstraint.activate([
      tableView.topAnchor.constraint(equalTo: view.topAnchor),
      tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      emptyView.topAnchor.constraint(equalTo: view.topAnchor),
      emptyView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      emptyView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      emptyView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
    ])
    
    NotificationCenter.default.addObserver(self,
                                           selector: #selector(favoritesChanged),
                                           name: FavoritesStore.didChangeNotification, object: nil)
    
    reload()
  }
  
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    reload()
  }
  
  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    startRefreshTimer()
  }
  
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    stopRefreshTimer()
  }
  
  deinit {
    NotificationCenter.default.removeObserver(self)
    stopRefreshTimer()
  }
  
  private func startRefreshTimer() {
    guard refreshTimer == nil else { return }
    let t = Timer(timeInterval: 60, repeats: true) { [weak self] _ in
      self?.tableView.reloadData()
    }
    t.tolerance = 5
    RunLoop.main.add(t, forMode: .common)
    refreshTimer = t
    print("⏱️ [FavoritesViewController] refreshTimer — started")
  }
  
  private func stopRefreshTimer() {
    refreshTimer?.invalidate()
    refreshTimer = nil
    print("⏱️ [FavoritesViewController] refreshTimer — stopped")
  }
  
  private func reload() {
    let store   = FavoritesStore.shared
    let hasAny  = !store.destinations.isEmpty || !store.countries.isEmpty
    tableView.isHidden  = !hasAny
    emptyView.isHidden  = hasAny
    tableView.reloadData()
  }
  
  @objc private func favoritesChanged() { reload() }
  
  @objc private func goToDiscover() {
    tabBarController?.selectedIndex = 0
  }
}

extension FavoritesViewController: UITableViewDataSource, UITableViewDelegate {
  
  func numberOfSections(in tableView: UITableView) -> Int { Section.allCases.count }
  
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    Section(rawValue: section) == .destinations
    ? FavoritesStore.shared.destinations.count
    : FavoritesStore.shared.countries.count
  }
  
  func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
    let sec = Section(rawValue: section)!
    let count = sec == .destinations
    ? FavoritesStore.shared.destinations.count
    : FavoritesStore.shared.countries.count
    return count > 0 ? "\(sec.title) (\(count))" : nil
  }
  
  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    if Section(rawValue: indexPath.section) == .destinations {
      let cell = tableView.dequeueReusableCell(withIdentifier: DestFavCell.reuseID, for: indexPath) as! DestFavCell
      let saved = FavoritesStore.shared.destinations[indexPath.row]
      cell.configure(saved: saved)
      return cell
    } else {
      let cell = tableView.dequeueReusableCell(withIdentifier: CountryFavCell.reuseID, for: indexPath) as! CountryFavCell
      let saved = FavoritesStore.shared.countries[indexPath.row]
      cell.configure(saved: saved)
      return cell
    }
  }
  
  func tableView(_ tableView: UITableView,
                 trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
  -> UISwipeActionsConfiguration? {
    let delete = UIContextualAction(style: .destructive, title: nil) { [weak self] _, _, done in
      self?.deleteItem(at: indexPath)
      done(true)
    }
    delete.image = UIImage(systemName: "heart.slash.fill")
    delete.backgroundColor = .systemRed
    return UISwipeActionsConfiguration(actions: [delete])
  }
  
  private func deleteItem(at indexPath: IndexPath) {
    if Section(rawValue: indexPath.section) == .destinations {
      let saved = FavoritesStore.shared.destinations[indexPath.row]
      FavoritesStore.shared.toggle(savedDestToDestination(saved))
    } else {
      let saved = FavoritesStore.shared.countries[indexPath.row]
      FavoritesStore.shared.toggle(savedCountryToCountry(saved))
    }
  }
  
  func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath, animated: true)
    guard Section(rawValue: indexPath.section) == .destinations else { return }
    let saved = FavoritesStore.shared.destinations[indexPath.row]
    let dest  = savedDestToDestination(saved)
    let vc    = DestinationDetailViewController(destination: dest)
    let nav   = UINavigationController(rootViewController: vc)
    if let sheet = nav.sheetPresentationController {
      sheet.detents = [.medium(), .large()]
      sheet.prefersGrabberVisible = true
      sheet.preferredCornerRadius = 24
    }
    present(nav, animated: true)
  }
  
  // MARK: Helpers
  
  private func savedDestToDestination(_ saved: SavedDestination) -> Destination {
    // Try to find the full destination in the popular list; fall back to a stub
    if let found = Destination.popular.first(where: { $0.slug == saved.slug }) {
      var d = found
      d.imageURL = saved.imageURL ?? found.imageURL
      return d
    }
    return Destination(id: saved.slug, slug: saved.slug,
                       name: saved.name, wikiTitle: saved.name,
                       region: .europe, imageURL: saved.imageURL)
  }
  
  private func savedCountryToCountry(_ saved: SavedCountry) -> Country {
    Country(id: saved.cca2, cca2: saved.cca2,
            commonName: saved.commonName, officialName: saved.commonName,
            capital: [saved.capital], region: saved.region,
            subregion: "", population: 0, area: 0,
            flagPNG: saved.flagPNG, languages: [])
  }
}

private final class DestFavCell: UITableViewCell {
  static let reuseID = "DestFavCell"
  private let photoView  = UIImageView()
  private let gradient   = CAGradientLayer()
  private let nameLabel  = UILabel()
  private let scoreLabel = UILabel()
  
  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    
    photoView.contentMode = .scaleAspectFill
    photoView.clipsToBounds = true
    photoView.layer.cornerRadius = 12
    photoView.translatesAutoresizingMaskIntoConstraints = false
    
    gradient.locations = [0, 1]
    photoView.layer.insertSublayer(gradient, at: 0)
    
    nameLabel.font = .systemFont(ofSize: 16, weight: .semibold)
    nameLabel.translatesAutoresizingMaskIntoConstraints = false
    
    scoreLabel.font = .systemFont(ofSize: 13)
    scoreLabel.textColor = .secondaryLabel
    scoreLabel.translatesAutoresizingMaskIntoConstraints = false
    
    [photoView, nameLabel, scoreLabel].forEach { contentView.addSubview($0) }
    NSLayoutConstraint.activate([
      photoView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
      photoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
      photoView.widthAnchor.constraint(equalToConstant: 58),
      photoView.heightAnchor.constraint(equalToConstant: 58),
      
      nameLabel.topAnchor.constraint(equalTo: photoView.topAnchor, constant: 6),
      nameLabel.leadingAnchor.constraint(equalTo: photoView.trailingAnchor, constant: 14),
      nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
      
      scoreLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
      scoreLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
    ])
    accessoryType = .disclosureIndicator
  }
  
  required init?(coder: NSCoder) { fatalError() }
  
  override func layoutSubviews() {
    super.layoutSubviews()
    gradient.frame = photoView.bounds
  }
  
  func configure(saved: SavedDestination) {
    nameLabel.text  = saved.name
    scoreLabel.text = saved.score != nil ? "⭐ \(String(format: "%.0f", saved.score!)) puan" : "Şehir"
    
    let (c1, c2) = AppStyle.gradientColors(for: saved.slug)
    gradient.colors      = [c1.cgColor, c2.cgColor]
    gradient.startPoint  = CGPoint(x: 0, y: 0)
    gradient.endPoint    = CGPoint(x: 1, y: 1)
    photoView.image      = nil
    
    if let url = saved.imageURL {
      ImageLoader.shared.load(url: url) { [weak self] img in
        guard let self = self else { return }
        if img != nil {
          UIView.transition(with: self.photoView, duration: 0.25, options: .transitionCrossDissolve) {
            self.photoView.image = img
          }
        }
      }
    }
  }
}

private final class CountryFavCell: UITableViewCell {
  static let reuseID = "CountryFavCell"
  private let flagView    = UIImageView()
  private let nameLabel   = UILabel()
  private let detailLabel = UILabel()
  
  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    
    flagView.contentMode = .scaleAspectFill
    flagView.clipsToBounds = true
    flagView.layer.cornerRadius = 6
    flagView.layer.borderWidth = 0.5
    flagView.layer.borderColor = UIColor.separator.cgColor
    flagView.backgroundColor = .secondarySystemFill
    flagView.translatesAutoresizingMaskIntoConstraints = false
    
    nameLabel.font = .systemFont(ofSize: 16, weight: .semibold)
    nameLabel.translatesAutoresizingMaskIntoConstraints = false
    
    detailLabel.font = .systemFont(ofSize: 13)
    detailLabel.textColor = .secondaryLabel
    detailLabel.translatesAutoresizingMaskIntoConstraints = false
    
    [flagView, nameLabel, detailLabel].forEach { contentView.addSubview($0) }
    NSLayoutConstraint.activate([
      flagView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
      flagView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
      flagView.widthAnchor.constraint(equalToConstant: 58),
      flagView.heightAnchor.constraint(equalToConstant: 38),
      
      nameLabel.topAnchor.constraint(equalTo: flagView.topAnchor),
      nameLabel.leadingAnchor.constraint(equalTo: flagView.trailingAnchor, constant: 14),
      nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
      
      detailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
      detailLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
    ])
  }
  
  required init?(coder: NSCoder) { fatalError() }
  
  func configure(saved: SavedCountry) {
    nameLabel.text   = saved.commonName
    detailLabel.text = "\(saved.region)\(saved.capital.isEmpty ? "" : " · \(saved.capital)")"
    flagView.setRemoteImage(url: saved.flagPNG)
  }
}
