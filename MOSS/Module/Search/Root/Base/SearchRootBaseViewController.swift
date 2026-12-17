//
//  SearchRootBaseViewController.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

class SearchRootBaseViewController: BaseViewController, SearchRootResultViewDelegate, SearchMoreViewControllerDelegate {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        searchBar.searchTextField.becomeFirstResponder()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        searchBar.searchTextField.resignFirstResponder()
    }

    // MARK: - Data

    let manager = SearchManager()
    private(set) var searchText: String?

    /// subclass should override this method to perform search action
    func beginSearch() {}

    func clearSearch() {
        searchText = nil
        resultView.searchText = nil
        resultView.reloadData()
    }

    var resultViewType: SearchRootResultView.ViewType {
        return .normal
    }

    weak var searchMoreVC: SearchMoreViewController?

    // MARK: - SearchRootResultViewDelegate

    func searchResultView(_ resultView: SearchRootResultView, modeleSelectable model: SearchBaseModel) -> Bool {
        return true
    }

    func searchResultView(_ resultView: SearchRootResultView, didSelectModel model: SearchBaseModel) {}

    func searchResultView(_ resultView: SearchRootResultView, didSelectMore cellType: SearchResultCellType) {
        enterSearchMore(cellType: cellType)
    }

    // MARK: - SearchMoreViewControllerDelegate

    func searchMore(_ viewController: SearchMoreViewController, isModelSelected model: SearchBaseModel) -> Bool {
        return false
    }

    func searchMore(_ viewController: SearchMoreViewController, modeleSelectable model: SearchBaseModel) -> Bool {
        return true
    }

    func searchMore(_ viewController: SearchMoreViewController, didSelectModel model: SearchBaseModel) {}

    // MARK: - Subview

    override func setupSubviews() {
        view.addSubview(searchBar)
        view.addSubview(resultView)
    }

    override func buildConstaints() {
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.height.equalTo(SearchBaseUI.Bar.height + SAFE_AREA_INSETS.top)
            make.top.equalToSuperview()
        }
        resultView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
    }

    lazy var searchBar: SearchBar = {
        let bar = SearchBar()
        bar.searchDidCancelBlock = { [weak self] in
            guard let self else { return }
            navigationController?.popViewController(animated: true)
        }
        bar.textDidChangedBlock = { [weak self] text in
            guard let self else { return }
            searchText = text
            if isEmptyString(text) {
                clearSearch()
            } else {
                beginSearch()
            }
        }
        bar.searchDidReturnBlock = { [weak self] text in
            guard let self else { return }
            searchText = text
            beginSearch()
        }
        bar.searchDidClearBlock = { [weak self] in
            guard let self else { return }
            clearSearch()
        }
        return bar
    }()

    lazy var resultView: SearchRootResultView = {
        let view = SearchRootResultView(viewType: resultViewType)
        view.delegate = self
        return view
    }()
}

extension SearchRootBaseViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_translucentNavigationBar: Bool {
        return true
    }
}
