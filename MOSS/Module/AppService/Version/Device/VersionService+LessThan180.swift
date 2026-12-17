//
//  VersionService+LessThan180.swift
//  MOSS
//

import MossClientDB

extension VersionService {

    /// Handles the upgrade migration for versions below 1.8.0
    /// Logs out the current account and clears the DB data of all accounts
    func performDeviceMigrationLessThan173Version() {
        AccountServiceInstance()?.forceLogout(postNotification: false)
        UserDatabaseHelper.deleteAllUserDatabases()

        // The app then enters ``StartUpRootViewController``
        // Depending on the number of accounts, shows the welcome page or the account list page
        // When entering the account list page here, the "version update" hint needs to be shown
        AccountServiceInstance()?.markAccountManagerNeedShowUpdateTip()
    }
}
