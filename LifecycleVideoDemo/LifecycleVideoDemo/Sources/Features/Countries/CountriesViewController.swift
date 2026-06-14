import UIKit

final class CountriesViewController: BaseViewController {
  
  private enum Section: Hashable { case main }
  private typealias DS = UITableViewDiffableDataSource<Section, String>   // item = cca2
  
  private var allCountries:      [Country] = []
  private var filteredCountries: [Country] = []
  
  private var searchDebounceTimer: Timer?
  
  private lazy var tableView: UITableView = {
    let tv = UITableView(frame: .zero, style: .plain)
    tv.register(CountryCell.self, forCellReuseIdentifier: CountryCell.reuseID)
    tv.rowHeight = 68
    tv.translatesAutoresizingMaskIntoConstraints = false
    return tv
  }()
  
  private lazy var dataSource: DS = {
    DS(tableView: tableView) { [weak self] tv, ip, code in
      let cell = tv.dequeueReusableCell(withIdentifier: CountryCell.reuseID, for: ip) as! CountryCell
      if let c = self?.filteredCountries.first(where: { $0.cca2 == code }) { cell.configure(country: c) }
      return cell
    }
  }()
  
  private lazy var searchController: UISearchController = {
    let sc = UISearchController(searchResultsController: nil)
    sc.searchResultsUpdater = self
    sc.obscuresBackgroundDuringPresentation = false
    sc.searchBar.placeholder = "Ülke ara…"
    return sc
  }()
  
  private let activityIndicator: UIActivityIndicatorView = {
    let a = UIActivityIndicatorView(style: .large)
    a.hidesWhenStopped = true
    a.translatesAutoresizingMaskIntoConstraints = false
    return a
  }()
  
  override func viewDidLoad() {
    super.viewDidLoad()
    title = "Ülkeler"
    view.backgroundColor = .systemBackground
    
    navigationItem.searchController = searchController
    navigationItem.hidesSearchBarWhenScrolling = false
    definesPresentationContext = true
    
    view.addSubview(tableView)
    view.addSubview(activityIndicator)
    tableView.delegate = self
    
    NSLayoutConstraint.activate([
      tableView.topAnchor.constraint(equalTo: view.topAnchor),
      tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
    ])
    
    activityIndicator.startAnimating()
    loadData()
  }
  
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    cancelDebounce()
  }
  
  deinit {
    cancelDebounce()
  }
  
  private func scheduleSearch(query: String) {
    cancelDebounce()
    let t = Timer(timeInterval: 0.3, repeats: false) { [weak self] _ in
      self?.applyFilter(query: query)
    }
    RunLoop.main.add(t, forMode: .common)
    searchDebounceTimer = t
    print("⏱️ [CountriesViewController] searchDebounceTimer — scheduled for: \"\(query)\"")
  }
  
  private func cancelDebounce() {
    searchDebounceTimer?.invalidate()
    searchDebounceTimer = nil
  }
  
  private func loadData() {
    CountryService.shared.fetchAllCountries { [weak self] result in
      guard let self = self else { return }
      self.activityIndicator.stopAnimating()
      switch result {
      case .failure(let e):
        print("❌ [CountriesViewController] fetch error: \(e)")
      case .success(let list):
        self.allCountries      = list
        self.filteredCountries = list
        self.applySnapshot(animated: false)
      }
    }
  }
  
  private func applyFilter(query: String) {
    if query.isEmpty {
      filteredCountries = allCountries
    } else {
      filteredCountries = allCountries.filter {
        $0.commonName.localizedCaseInsensitiveContains(query) ||
        $0.capital.joined().localizedCaseInsensitiveContains(query) ||
        $0.region.localizedCaseInsensitiveContains(query)
      }
    }
    applySnapshot(animated: true)
  }
  
  private func applySnapshot(animated: Bool) {
    var snap = NSDiffableDataSourceSnapshot<Section, String>()
    snap.appendSections([.main])
    snap.appendItems(filteredCountries.map(\.cca2))
    dataSource.apply(snap, animatingDifferences: animated)
  }
}

extension CountriesViewController: UISearchResultsUpdating {
  func updateSearchResults(for searchController: UISearchController) {
    scheduleSearch(query: searchController.searchBar.text ?? "")
  }
}

extension CountriesViewController: UITableViewDelegate {
  func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath, animated: true)
    guard let code = dataSource.itemIdentifier(for: indexPath),
          let country = filteredCountries.first(where: { $0.cca2 == code }) else { return }
    let vc  = CountryDetailViewController(country: country)
    let nav = UINavigationController(rootViewController: vc)
    if let sheet = nav.sheetPresentationController {
      sheet.detents = [.medium(), .large()]
      sheet.prefersGrabberVisible = true
      sheet.preferredCornerRadius = 24
    }
    present(nav, animated: true)
  }
}

private final class CountryCell: UITableViewCell {
  static let reuseID = "CountryCell"
  private let flagView    = UIImageView()
  private let nameLabel   = UILabel()
  private let detailLabel = UILabel()
  private let regionBadge = UILabel()
  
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
    
    detailLabel.font = .systemFont(ofSize: 12)
    detailLabel.textColor = .secondaryLabel
    detailLabel.translatesAutoresizingMaskIntoConstraints = false
    
    regionBadge.font = .systemFont(ofSize: 11, weight: .medium)
    regionBadge.textColor = AppStyle.tintColor
    regionBadge.translatesAutoresizingMaskIntoConstraints = false
    
    contentView.addSubview(flagView)
    contentView.addSubview(nameLabel)
    contentView.addSubview(detailLabel)
    contentView.addSubview(regionBadge)
    
    NSLayoutConstraint.activate([
      flagView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
      flagView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
      flagView.widthAnchor.constraint(equalToConstant: 56),
      flagView.heightAnchor.constraint(equalToConstant: 36),
      
      nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
      nameLabel.leadingAnchor.constraint(equalTo: flagView.trailingAnchor, constant: 14),
      nameLabel.trailingAnchor.constraint(equalTo: regionBadge.leadingAnchor, constant: -8),
      
      regionBadge.centerYAnchor.constraint(equalTo: nameLabel.centerYAnchor),
      regionBadge.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
      
      detailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 3),
      detailLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
      detailLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
    ])
    
    accessoryType = .disclosureIndicator
  }
  
  required init?(coder: NSCoder) { fatalError() }
  
  func configure(country: Country) {
    nameLabel.text   = country.commonName
    detailLabel.text = country.capitalText.isEmpty ? country.region : "🏛 \(country.capitalText)"
    regionBadge.text = country.region
    flagView.setRemoteImage(url: country.flagPNG)
  }
}
