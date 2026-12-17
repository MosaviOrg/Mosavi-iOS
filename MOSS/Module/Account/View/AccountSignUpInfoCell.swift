//
//  AccountSignUpInfoCell.swift
//  MOSS
//

import UIKit
import SnapKit
import YYText
import Combine
import CombineCocoa
import MossKit

enum SignUpCellType: Int, CaseIterable {
    case block = 0
    case name = 1
    case description = 2
    case gender = 3
    case region = 4
    
    var cellTitle: String? {
        switch self {
        case .name:
            return "user_name_title".localized + "*"
        case .description:
            return "description_title".localized
        case .gender:
            return "gender_title".localized
        case .region:
            return "region_title".localized
        default:
            return nil
        }
    }
    
    var cellPlaceholderString: String? {
        switch self {
        case .name:
            return "user_name_tips".localized
        case .description:
            return "description_tips".localized
        case .region:
            return "region_tips".localized
        default:
            return nil
        }
    }
}

/// InfoView base cell
/// Default: left label + right textField
/// Cell with dynamic height
class AccountSignUpInfoCell: UIView {

    // MARK: Cell base
    static let CellHeight = 54.0
    static let CellClassMap: [SignUpCellType: AccountSignUpInfoCell.Type] = {
        var map = [SignUpCellType: AccountSignUpInfoCell.Type]()
        for type in SignUpCellType.allCases {
            switch type {
            case .description:
                map[type] = AccountSignUpInfoBioCell.self
            case .gender:
                map[type] = AccountSignUpInfoGenderCell.self
            default:
                map[type] = AccountSignUpInfoCell.self
            }
        }
        return map
    }()
    
    var cellHeight: CGFloat {
        return type != .block ? Self.CellHeight : UIDevice.onePixel
    }
    
    private(set) var type: SignUpCellType = .block
    private(set) var viewModel: AccountSignUpViewModel
    
    // MARK: Init
    deinit {
        removeObserver()
    }
    
    required init(type: SignUpCellType = .name, viewModel: AccountSignUpViewModel) {
        self.type = type
        self.viewModel = viewModel
        super.init(frame: .zero)
        setupSubviews()
        buildConstaints()
        updateCellHeight()
        addObserver()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMoveToWindow() {
        super.didMoveToWindow()
        rightTextField.kbMoving.kbMovingView = self.viewController()?.navigationController?.view
    }
    
    private func setupSubviews() {
        addSubview(sepeatorLine)
        guard type != .block else { return }
        addSubview(leftLabel)
        addSubview(rightTextField)
    }
    
    private func buildConstaints() {
        sepeatorLine.snp.makeConstraints { make in
            make.bottom.centerX.width.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
        guard type != .block else { return }
        leftLabel.snp.makeConstraints { make in
            make.height.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(4)
            make.width.equalTo(100)
        }
        rightTextField.snp.makeConstraints { make in
            make.height.centerY.equalToSuperview()
            make.left.equalTo(leftLabel.snp.right).offset(24)
            make.right.equalToSuperview()
        }
    }
    
    func updateCellHeight() {
        self.snp.makeConstraints { make in
            make.height.equalTo(self.cellHeight)
        }
    }
    
    // MARK: Observer
    var cancellableSet = Set<AnyCancellable>()
    private func addObserver() {
       rightTextField.textPublisher
            .removeDuplicates()
            .sink { [weak self] str in
                guard let self else { return }
                self.rightTextField.text = str
                switch self.type {
                case .name:
                    self.viewModel.inputUserName = str
                case .region:
                    self.viewModel.inputRegion = str
                default:
                    return
                }
            }.store(in: &cancellableSet)
    }
    
    private func removeObserver() {
        cancellableSet.removeAll()
    }
    
    // MARK: Subview
    lazy var sepeatorLine: UIView = {
        let line = UIView()
        line.backgroundColor = .componentStroke
        return line
    }()
    lazy var leftLabel: UILabel = {
        let label = UILabel()
        label.text = type.cellTitle
        label.textColor = .textColorPrimary
        label.font = .pingFangMedium(ofSize: .titleMedium)
        return label
    }()
    lazy var rightTextField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .clear
        textField.font = .pingFangRegular(ofSize: .titleMedium)
        textField.textColor = .textColorPrimary
        textField.returnKeyType = .done
        textField.delegate = self
        if let str = self.type.cellPlaceholderString {
            let attrStr = NSMutableAttributedString(string: str)
            attrStr.yy_font = .pingFangRegular(ofSize: .titleMedium)
            attrStr.yy_color = .textColorDisabled
            textField.attributedPlaceholder = attrStr
        }
        if let topVC = Responder.topViewController {
            textField.kbMoving.kbMovingView = topVC.view
        }
        return textField
    }()
}

extension AccountSignUpInfoCell: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) ?? string
        if string == " " {
            // If the input is a space and the current text is empty, disallow the space
            return !currentText.trimmingCharacters(in: .whitespaces).isEmpty
        }

        return true
    }
}
