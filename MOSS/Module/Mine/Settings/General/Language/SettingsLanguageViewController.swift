//
//  SettingsLanguageViewController.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import UIKit
import SnapKit
import CrowdinSDK
import MossKit

class SettingsLanguageViewController: BaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
    }
    
    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(tableView)
    }
    
    override func buildConstaints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
    }
    
    // MARK: Language
    var originalLanguage = SettingsServiceInstance.appLanguage
    var currentLanguage = SettingsServiceInstance.appLanguage
    private var isChangingLanguage = false
    var localizations: [String] {
        return LanguageCellType.allCases.map { $0.rawValue }
    }

    // MARK: Action
    private func didSelectedLanguage() {
        changeLanguage(to: currentLanguage)
    }

    private func changeLanguage(to language: String, dismissAfterChange: Bool = false) {
        guard !isChangingLanguage else { return }
        guard SettingsServiceInstance.appLanguage != language else {
            if dismissAfterChange { dismiss(animated: true) }
            return
        }
        isChangingLanguage = true
        let wasModalInPresentation = isModalInPresentation
        isModalInPresentation = true
        view.isUserInteractionEnabled = false
        beginLoading()
        SettingsServiceInstance.setAppLanguage(language) { [weak self] error in
            guard let self = self else { return }
            self.endLoading()
            self.isChangingLanguage = false
            self.isModalInPresentation = wasModalInPresentation
            self.view.isUserInteractionEnabled = true
            if let error = error {
                MSLogger.error("Failed to download translations during language change; using available translations: \(error)")
            }
            self.currentLanguage = SettingsServiceInstance.appLanguage
            self.navigationBar.title = "settings_language_title".localized
            self.tableView.reloadData()
            if dismissAfterChange { self.dismiss(animated: true) }
        }
    }

    @objc private func cancelButtonAction() {
        changeLanguage(to: originalLanguage, dismissAfterChange: true)
    }

    @objc private func doneButtonAction() {
        guard !isChangingLanguage else { return }
        dismiss(animated: true)
    }

    // MARK: TableView
    private let headerIdentifier = "\(SettingsLanguageViewController.self)_header"
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.register(LanguageSelectCell.self, forCellReuseIdentifier: LanguageSelectCell.cellIdentifier)
        tableView.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: headerIdentifier)
        return tableView
    }()
    
    // MARK: Subview
    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.title = "settings_language_title".localized
        bar.cancelButton.addTarget(self, action: #selector(cancelButtonAction), for: .touchUpInside)
        bar.doneButton.addTarget(self, action: #selector(doneButtonAction), for: .touchUpInside)
        return bar
    }()
}

extension SettingsLanguageViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return localizations.count
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 8.0
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return tableView.dequeueReusableHeaderFooterView(withIdentifier: headerIdentifier)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return SettingsBaseUI.baseCellHeight
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: LanguageSelectCell.cellIdentifier, for: indexPath)
        if let languageCell = cell as? LanguageSelectCell {
            let localization = localizations[indexPath.row]
            if let language = LanguageCellType(rawValue: localization) {
                languageCell.language = language
                languageCell.hiddenSeparator = (indexPath.row+1 == localizations.count)
                languageCell.isSelected = currentLanguage == localization
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard !isChangingLanguage else { return }
        let cell = tableView.cellForRow(at: indexPath)
        if let languageCell = cell as? LanguageSelectCell {
            currentLanguage = languageCell.language.rawValue
        }
        didSelectedLanguage()
    }
}
