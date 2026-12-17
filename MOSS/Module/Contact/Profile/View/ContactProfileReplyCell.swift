//
//  ContactProfileReplyCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit
import MossKit

class ContactProfileReplyCell: BaseTableViewCell {

    var _userEntity: UserMetadataEntity?

    var cellType: ContactProfileCellType? = .reply

    // MARK: Action
    @objc private func replyButtonAction() {
        
    }
    
    // MARK: UI
    override func setupSubviews() {
        contentView.backgroundColor = .bgColorContainer
        contentView.addSubview(replyView)
        replyView.addSubview(replyTextView)
//        replyView.addSubview(replyButton)
    }
    
    override func buildConstraints() {
        replyView.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(ContactProfileBaseUI.contentLROffset)
            make.verticalEdges.equalToSuperview().inset(ContactProfileBaseUI.replyTBOffset)
        }
        replyTextView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
//        replyButton.snp.makeConstraints { make in
//            make.top.equalTo(replyTextView.snp.bottom).offset(5)
//            make.left.equalToSuperview().offset(8)
//            make.bottom.equalToSuperview().inset(5)
//        }
    }
    
    lazy var replyView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 6.0
        view.backgroundColor = .bgColorSecondarycontainer
        return view
    }()
    lazy var replyTextView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 6.0
        textView.backgroundColor = .bgColorSecondarycontainer
        let tbInset = ContactProfileBaseUI.replyTBOffset
        textView.textContainerInset = UIEdgeInsets(top: tbInset, left: 5, bottom: tbInset, right: 5)
        textView.font = UIFont.pingFangRegular(ofSize: .bodyMedium)
        textView.textColor = .textColorPrimary
        textView.isEditable = false
        textView.kbMoving.enable = false
        return textView
    }()
    lazy var replyButton: CustomButton = {
        let button = CustomButton()
        button.titleColor = .brand7
        button.titleFont = .pingFangRegular(ofSize: .bodyMedium)
        button.titleText = "user_profile_reply_button".localized
        button.sizeToFit()
        return button
    }()
}

extension ContactProfileReplyCell: ContactProfileCellProtocol {

    static func calculateCellHeight(applyEntity: ContactApplyEntity,
                                    userEntity: UserMetadataEntity?) -> CGFloat {
        let attributedString = buildReplyAttributedString(applyEntity: applyEntity,
                                                          userEntity: userEntity)
        let width = SCREEN_WIDTH - ContactProfileBaseUI.contentLROffset * 2.0
        let size: CGSize = .init(width: width, height: .greatestFiniteMagnitude)
        let rect = attributedString.boundingRect(with: size,
                                                 options: [.usesLineFragmentOrigin, .usesFontLeading],
                                                 context: nil)
        let height = min(rect.height, ContactProfileBaseUI.replyTextHeight)
        return height + ContactProfileBaseUI.replyTBOffset * 4.0
    }

    func updateUI(with userEntity: UserMetadataEntity) {
        _userEntity = userEntity
    }

    func updateUI(with applyEntity: ContactApplyEntity) {
        let attributedString = Self.buildReplyAttributedString(applyEntity: applyEntity,
                                                               userEntity: _userEntity)
        let height = Self.calculateCellHeight(applyEntity: applyEntity,
                                              userEntity: _userEntity)
        let textHeight = height - ContactProfileBaseUI.replyTBOffset * 4.0
        replyTextView.isScrollEnabled = textHeight == ContactProfileBaseUI.replyTextHeight
        replyTextView.attributedText = attributedString
    }

    static func buildReplyAttributedString(applyEntity: ContactApplyEntity,
                                           userEntity: UserMetadataEntity?) -> NSAttributedString {
        let text = applyEntity.displayReplyText(userEntity: userEntity)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = ContactProfileBaseUI.replyTextLineHeight
        let isDark = SettingsServiceInstance.isDarkInterfaceStyle
        let color: UIColor = isDark == true ? .white80 : .black90
        let attributedString = NSAttributedString(string: text, attributes: [
            .paragraphStyle: paragraphStyle,
            .font: UIFont.pingFangRegular(ofSize: .bodyMedium),
            .foregroundColor: color
        ])
        return attributedString
    }
}
