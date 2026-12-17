//
//  DiscoverTabTableView.swift
//  MOSS
//

class DiscoverTabTableView: UITableView {

    let viewModel: DiscoverTabViewModel
    init(viewModel: DiscoverTabViewModel) {
        self.viewModel = viewModel
        super.init(frame: .zero, style: .plain)
        backgroundColor = .clear
        setupTableView()
    }

    override init(frame: CGRect, style: UITableView.Style) {
        fatalError("init(coder:) has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        reloadData()
    }

    private func setupTableView() {
        delegate = self
        dataSource = self
        separatorStyle = .none
        sectionHeaderTopPadding = 0.0

        DiscoverTabCellType.allCases.forEach { cellType in
            register(cellType.cellClass, forCellReuseIdentifier: cellType.cellIdentifier)
        }
    }
}

extension DiscoverTabTableView: UITableViewDelegate, UITableViewDataSource {
    var cellTypes: [DiscoverTabCellType] {
        return [.moments]
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellTypes.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellTypes[indexPath.row]
        return cellType.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellTypes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let cell = cell as? DiscoverTabMomentsCell {
            var userModel: MomentsUserModel?
            if let post = viewModel.newPost {
                userModel = momentsService?.userManager?.userModel(for: post.authorPubkey)
            }

            cell.updateUI(post: viewModel.newPost, userModel: userModel, interactionCount: viewModel.interactionData?.count)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellTypes[indexPath.row]
        switch cellType {
        case .moments:
            pushToMoments()
        }
    }
}
