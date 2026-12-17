//
//  PubkeySearchResultView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

class PubkeySearchResultView: BaseView {

    enum ViewType {
        case none
        case emptyUser
        case currUser
    }

    var searchingViewDidTappedBlock: (() -> Void)?
    
    var searchText: String? {
        didSet {
            if isEmptyString(searchText) {
                resultType = .none
            }
            updateUI()
        }
    }
    
    var resultType: ViewType = .none {
        didSet {
            updateUI()
        }
    }
    
    private func updateUI() {
        searchingView.isHidden = resultType != .none || isEmptyString(searchText)
        searchContextLabel.text = searchText
        switch resultType {
        case .none:
            backgroundColor = .bgColorContainer
            tipLabel.text = nil
            tipLabel.isHidden = true
        case .emptyUser:
            backgroundColor = .bgColorPage
            tipLabel.text = "add_contacts_user_not_found".localized
            tipLabel.isHidden = false
        case .currUser:
            backgroundColor = .bgColorPage
            tipLabel.text = "add_contacts_add_oneself".localized
            tipLabel.isHidden = false
        }
    }
    
    // MARK: - UI

    let searchingViewHeight = 54.0
    let resultIconWH = 38.0
    let resultIconTopOffset = 8.0
    let resultIconLROffset = 16.0
    let resultErrorHeight = 120.0

    override func setupSubviews() {
        backgroundColor = .bgColorContainer
        addSubview(searchingView)
        searchingView.addSubview(searchIcon)
        searchingView.addSubview(searchTitleLabel)
        searchingView.addSubview(searchContextLabel)
        addSubview(tipLabel)
    }
    
    override func buildConstraints() {
        searchingView.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(searchingViewHeight)
        }
        searchIcon.snp.makeConstraints { make in
            make.width.height.equalTo(resultIconWH)
            make.left.equalToSuperview().offset(resultIconLROffset)
            make.top.equalToSuperview().offset(resultIconTopOffset)
        }
        searchTitleLabel.snp.makeConstraints { make in
            make.left.equalTo(searchIcon.snp.right).offset(resultIconLROffset)
            make.centerY.equalTo(searchIcon)
            make.width.equalTo(searchTitleLabel.intrinsicContentSize.width)
        }
        searchContextLabel.snp.makeConstraints { make in
            make.left.equalTo(searchTitleLabel.snp.right)
            make.centerY.equalTo(searchTitleLabel)
            make.right.equalToSuperview().inset(resultIconLROffset)
        }
        tipLabel.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(resultErrorHeight)
        }
    }
    
    lazy var searchingView: UIView = {
        let view = UIView()
        view.isHidden = true
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.searchingViewDidTappedBlock?()
        }
        view.addGestureRecognizer(tap)
        return view
    }()
    lazy var searchIcon: UIImageView = {
        return UIImageView(image: .contactAddSearch)
    }()
    lazy var searchTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.text = "universal_search".localized + ": "
        label.sizeToFit()
        return label
    }()
    lazy var searchContextLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .brand7
        label.numberOfLines = 1
        return label
    }()
    lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.backgroundColor = .bgColorContainer
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()
}
