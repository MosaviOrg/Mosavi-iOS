//
//  GroupCallingMainView+Delegate.swift
//  MOSS
//

extension GroupCallingMainView: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filterMembers.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellIdentifier, for: indexPath)
        let model = filterMembers.value(of: indexPath.row)
        if let cell = cell as? GroupCallingMemberCell {
            cell.model = model
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) as? GroupCallingMemberCell,
           let model = cell.model {
            // main view is self, switch camera to this cell
            if mainPubkey == initMainPubkey {
                cameraBackView = cell.cameraContainer
            }
            updateMainView(pubkey: model.pubkey)
        }
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if let cell = cell as? GroupCallingMemberCell,
           let model = cell.model {
            if model.pubkey == initMainPubkey {
                cameraBackView = cell.cameraContainer
            }
        }
    }
}
