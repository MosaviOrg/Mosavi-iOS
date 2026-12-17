//
//  AppSettings+Call.swift
//  MOSS
//

extension AppSettings {
    struct Call {
        /// Maximum number of participants in a group call
        static var groupCallingMaxCount: Int {
            return remoteConfig(.call).value("max_calling_member_count") ?? 15
        }

        /// Whether to show the new-call version hint on the group member selection page
        static var enableNewCallVersionTips: Bool {
            return remoteConfig(.call).value("enable_new_call_version_tips") ?? false
        }
    }
}
