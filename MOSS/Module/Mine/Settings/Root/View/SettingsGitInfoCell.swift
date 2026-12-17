//
//  SettingsGitInfoCell.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

extension SettingsCellType {

    func gitInfoHeight(width: CGFloat) -> CGFloat {
        let infoWidth = width - 20.0 * 2
        let text = SettingsGitInfoCell.gitInfo
        let font = UIFont.pingFangRegular(ofSize: .bodySmall)
        let textHeight = text.height(ofFont: font, maxWidth: infoWidth)

        return ceil(textHeight) + 20.0
    }
}

class SettingsGitInfoCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private static func loadGitInfo() -> [String: Any]? {
        if let path = Bundle.main.path(forResource: "GitInfo", ofType: "plist"),
           let gitInfo = NSDictionary(contentsOfFile: path) as? [String: Any] {
            return gitInfo
        }
        return nil
    }

    static var gitInfo: String {
        var text = ""
        if let gitInfo = loadGitInfo() {
            if let branch = gitInfo["GITBranch"] as? String {
                text += (branch + "\n")
            }
            if let commitHash = gitInfo["GITCommitHash"] as? String {
                text += (commitHash + "\n")
            }
            if let commitDate = gitInfo["GITCommitDate"] as? String {
                text += (commitDate + "\n")
            }
        }
        text += "Build Configuration: \(AppTool.buildConfig)\n"
        return text
    }

    override func setupSubviews() {
        contentView.addSubview(infoTextView)
    }

    override func buildConstraints() {
        infoTextView.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(20.0)
            make.verticalEdges.equalToSuperview()
        }
    }

    lazy var infoTextView: UITextView = {
        let textView = UITextView()
        textView.font = .pingFangRegular(ofSize: .bodySmall)
        textView.textColor = .textColorSecondary
        textView.textAlignment = .center
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.text = SettingsGitInfoCell.gitInfo
        textView.backgroundColor = .clear

        textView.dataDetectorTypes = []
        textView.allowsEditingTextAttributes = false
        textView.isSelectable = true

        return textView
    }()
}
