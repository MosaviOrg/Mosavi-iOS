//
//  DiscoverTabViewModel.swift
//  MOSS
//

import MossKit

class DiscoverTabViewModel {
    /// Unread interaction messages
    var interactionData: MomentsSubscriber.InteractionData? {
        return momentsService?.subscriber?.interactionData
    }

    /// New posts
    var newPost: MomentsPost? {
        return momentsService?.subscriber?.newPost
    }
}
