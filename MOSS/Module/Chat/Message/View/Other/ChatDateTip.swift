//
//  ChatDateTip.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ChatDateTip: BaseView {

    let TextHeight = 20.0
    let TextTBPadding = 2.0
    let TextLRPadding = 10.0

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    static var dateFormatter = DateFormatter()
    var formatter: DateFormatter {
        return Self.dateFormatter
    }
    static var calendar = Calendar.current
    var calendar: Calendar {
        return Self.calendar
    }

    var date: Date? {
        didSet {
            if let date {
                let now = Date.now
                let locale = Locale(identifier: SettingsServiceInstance.appLanguage)
                formatter.locale = locale
                // Check if the date is within this year
                if calendar.isDate(date, equalTo: now, toGranularity: .year) {
                    formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "MMMd", options: 0, locale: locale)
                    dateLabel.text = formatter.string(from: date)
                } else {
                    // For dates before this year
                    formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "yyyyMMMd", options: 0, locale: locale)
                    dateLabel.text = formatter.string(from: date)
                }
                self.isHidden = false
            } else {
                self.isHidden = true
                dateLabel.text = nil
            }
        }
    }

    // MARK: UI
    override func setupSubviews() {
        addSubview(backView)
        backView.addSubview(dateLabel)
    }

    override func buildConstraints() {
        dateLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        backView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(dateLabel.snp.width).inset(-TextLRPadding)
            make.height.equalTo(dateLabel.snp.height).inset(-TextTBPadding)
        }
    }

    lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .brand7
        view.layer.cornerRadius = (TextHeight + TextTBPadding) / 2.0
//        view.layer.masksToBounds = true
        view.layer.shadowOffset = .init(width: 0, height: 4)
        view.layer.shadowOpacity = 1.0
        view.layer.shadowColor = UIColor.black26.cgColor
        return view
    }()

    lazy var dateLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .white100
        return label
    }()
}
