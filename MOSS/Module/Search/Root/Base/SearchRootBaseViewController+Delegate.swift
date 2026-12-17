//
//  SearchRootBaseViewController+Delegate.swift
//  MOSS
//

extension SearchRootBaseViewController: SearchServicePresentResult {
    func updateSearch() {
        beginSearch()
        searchMoreVC?.beginSearch()
    }
}
