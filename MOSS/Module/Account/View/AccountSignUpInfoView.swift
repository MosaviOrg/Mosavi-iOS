//
//  AccountSignUpInfoView.swift
//  MOSS
//

import UIKit
import SnapKit

/// User sign-up page, info view
class AccountSignUpInfoView: UIView {
    
    // Stores the mapping of each type to its cell
    private var cellMap = [SignUpCellType: AccountSignUpInfoCell]()
    
    let viewModel: AccountSignUpViewModel

    // MARK: Init
    required init(viewModel: AccountSignUpViewModel) {
        self.viewModel = viewModel
        super.init(frame: .zero)
        setupSubviews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: Subview
    func setupSubviews() {
        var lastSnpBottom = self.snp.top
        for type in SignUpCellType.allCases {
            let cellClass = AccountSignUpInfoCell.CellClassMap[type]
            if let cellClass = cellClass {
                let cell = cellClass.init(type: type, viewModel: viewModel)
                cellMap[type] = cell
                addSubview(cell)
                cell.snp.makeConstraints { make in
                    make.top.equalTo(lastSnpBottom)
                    make.centerX.width.equalToSuperview()
                }
                lastSnpBottom = cell.snp.bottom
            }
        }
    }
}
