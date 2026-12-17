//
//  MossMenu.swift
//  MOSS
//

import SnapKit
import MossClientCore

enum MossMenuItems: String {
    case copy
    case delete
}

struct MossMenuConfiguration {
    var menuItems: [MossMenuItems]
    var action: ((MossMenuItems) -> Void)

    var superview: UIView
    var from: UIView
    var rect: CGRect
    /// Background color shown when selected; not shown if unset
    var activeBackground: UIColor?
    /// Background color restored after deselection; only effective when activeBackground has a value; defaults to .clear
    var originalBackgroundColor: UIColor?
}

class MossMenu: UIView {
    static let shared = MossMenu()
    static var isShowing: Bool {
        return shared.superview != nil
    }

    private(set) var configuration: MossMenuConfiguration?

    var action: ((MossMenuItems) -> Void)? {
        configuration?.action
    }
    var menuItems: [MossMenuItems] {
        configuration?.menuItems ?? []
    }
    var activeBackground: UIColor? {
        configuration?.activeBackground
    }
    var originalBackgroundColor: UIColor {
        configuration?.originalBackgroundColor ?? .clear
    }

    static func showMenu(with configuration: MossMenuConfiguration) {

        if configuration.menuItems.isEmpty {
            MSLogger.error("MossMenu: menuItems is empty")
            return
        }

        shared.configuration = configuration
        shared.addToSuperView(configuration.superview)
        shared.activeBackground(for: configuration.from)

        shared.becomeFirstResponder()

        let menuController = UIMenuController.shared
        menuController.menuItems = shared.menuItems.map { item in
            switch item {
            case .copy:
                return UIMenuItem(title: "chat_message_menu_copy".localized, action: #selector(copyAction))
            case .delete:
                return UIMenuItem(title: "universal_delete".localized, action: #selector(deleteAction))
            }
        }
        menuController.update()
        menuController.showMenu(from: configuration.from, rect: configuration.rect)
    }

    static func hideMenu() {
        UIMenuController.shared.hideMenu()
        shared.restoreOriginalBackground(for: shared.configuration?.from)
        shared.resignFirstResponder()
        shared.removeFromSuperView()
        shared.configuration = nil
    }

    // MARK: - Action

    @objc private func copyAction() {
        action?(.copy)
        /// Tapping a menu item does not trigger hitTest, so it must be called manually
        MossMenu.hideMenu()
    }

    @objc private func deleteAction() {
        action?(.delete)
        MossMenu.hideMenu()
    }

    // MARK: - Private

    /// If activeBackground is set, set the view's background color to activeBackground
    private func activeBackground(for view: UIView?) {
        if let activeBackground {
            view?.backgroundColor = activeBackground
        }
    }

    /// If activeBackground is set, restore the view's background color to originalBackgroundColor
    private func restoreOriginalBackground(for view: UIView?) {
        if activeBackground != nil {
            view?.backgroundColor = originalBackgroundColor
        }
    }

    private func addToSuperView(_ superview: UIView) {
        superview.addSubview(self)
        self.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func removeFromSuperView() {
        self.removeFromSuperview()
    }
}

extension MossMenu {
    override var canBecomeFirstResponder: Bool {
        return true
    }

    /// Events outside the menu are passed through to the underlying view
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        MossMenu.hideMenu()
        return nil
    }

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(copyAction) {
            return menuItems.contains(.copy)
        }
        if action == #selector(deleteAction) {
            return menuItems.contains(.delete)
        }
        return false
    }
}
