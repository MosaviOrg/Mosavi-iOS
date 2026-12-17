//
//  MessageManager+Model.swift
//  MOSS
//

import MossClientDB
import OrderedCollections

extension MessageManager {

    func buildDateModel(date: Date) -> MessageDateModel {
        return MessageDateModel.buildDateModel(date: date, chatType: chatType, chatID: chatId)
    }

    func buildDateModel(createdAt: Int64) -> MessageDateModel {
        let date = Date(timeIntervalSince1970: TimeInterval(createdAt))
        return buildDateModel(date: date)
    }

    /// Used after load more with the inverted list: generates models from the given entities and inserts them at the end of the data source
    /// - Parameters:
    ///   - entities: chronological order, i.e. oldest to newest
    /// - Returns: ordered Set of ``MessageModel``, reverse chronological, i.e. newest to oldest
    func generateAndAppendModels(entities: [MessageEntity]) -> OrderedSet<MessageModel> {
        var _oldData = orderedData
        // models in reverse chronological order, newest to oldest
        let models = generateModels(entities: entities)
        guard let firstNewModel = models.first else {
            return _oldData
        }
        // Remove the date row at the end of the old data
        if _oldData.last is MessageDateModel {
            _oldData.removeLast()
        }
        if let lastOldData = _oldData.last {
            // Check whether the oldest item of oldData and the newest item of newData fall on the same day
            if lastOldData.date.startOfDay != firstNewModel.date.startOfDay {
                let dateModel = buildDateModel(date: lastOldData.date)
                _oldData.append(dateModel)
            }
        }
        _oldData.append(contentsOf: models)
        return _oldData
    }

    /// Used after pull more with the inverted list: generates models from the given entities and inserts them at the front of the data source
    /// - Parameters:
    ///   - entities: chronological order, i.e. oldest to newest
    /// - Returns: ordered Set of ``MessageModel``, reverse chronological, i.e. newest to oldest
    func generateAndInsertModels(entities: [MessageEntity]) -> OrderedSet<MessageModel> {
        let _oldData = orderedData
        // models in reverse chronological order, newest to oldest
        var models = generateModels(entities: entities, insertDateModelToHeader: false)
        guard let lastNewModel = models.last else {
            return _oldData
        }
        if let firstOldModel = _oldData.first {
            // The newest item of oldData and the oldest item of newData are on different days: insert a date
            if firstOldModel.date.startOfDay != lastNewModel.date.startOfDay {
                let dateModel = buildDateModel(date: lastNewModel.date)
                models.append(dateModel)
            }
        } else {
            // oldData is empty: insert a date
            let dateModel = buildDateModel(date: lastNewModel.date)
            models.append(dateModel)
        }
        models.append(contentsOf: _oldData)
        return models
    }

    /// Generates models from the given entities
    /// - Date Models are computed automatically
    /// - Parameters:
    ///   - entities: must be in chronological order, i.e. oldest to newest
    ///   - insertDateModelToHeader: whether to insert a Date Model after the oldest data
    /// - Returns: ordered Set of ``MessageModel``, reverse chronological, i.e. newest to oldest
    func generateModels(entities: [MessageEntity], insertDateModelToHeader: Bool = true) -> OrderedSet<MessageModel> {
        let showMemberName = self.showMemberName
        var _data: OrderedSet<MessageModel> = []
        for (i, entity) in entities.enumerated() {
            var needDate = false
            if i == 0, insertDateModelToHeader {
                needDate = true
            } else if i > 0, let lastEntity = entities.value(of: i - 1) {
                let lastCreatedAtDate = Date(timeIntervalSince1970: TimeInterval(lastEntity.createdAt))
                let createdAtDate = Date(timeIntervalSince1970: TimeInterval(entity.createdAt))
                if lastCreatedAtDate.startOfDay != createdAtDate.startOfDay {
                    needDate = true
                }
            }
            if needDate {
                let dateModel = buildDateModel(createdAt: entity.createdAt)
                _data.append(dateModel)
            }
            let model = entity.transformModel(chatId: chatId, chatType: chatType)
            model.showMemberName = showMemberName && model.ownerType == .other
            _data.append(model)
        }
        return OrderedSet(_data.reversed())
    }

    /// Merges the given entities into orderedData and inserts Date Models automatically
    /// - Returns: ordered Set of ``MessageModel``, reverse chronological, i.e. newest to oldest
    func generateAndMergeModels(entities: [MessageEntity]) -> OrderedSet<MessageModel> {
        let showMemberName = self.showMemberName

        // Transform entities into MessageModel and merge them into orderedData
        let newModels = entities.map { entity in
            let model = entity.transformModel(chatId: chatId, chatType: chatType)
            model.showMemberName = showMemberName && model.ownerType == .other
            return model
        }

        var _oldData = orderedData

        // Merge new models into orderedData
        _oldData.formUnion(newModels)

        // Remove any existing MessageDateModel
        _oldData.removeAll { $0 is MessageDateModel }

        // Sort orderedData by date in descending order
        _oldData = OrderedSet(_oldData.sorted { $0.date < $1.date })

        // Traverse orderedData and insert MessageDateModel where needed
        var result: OrderedSet<MessageModel> = []
        for (i, model) in _oldData.enumerated() {
            // Insert date model for the first element
            if i == 0 {
                let dateModel = buildDateModel(date: model.date)
                result.append(dateModel)
            } else {
                // Check if the previous model and current model are on different days
                let previousModel = _oldData[i - 1]
                let previousDate = previousModel.date.startOfDay
                let currentDate = model.date.startOfDay

                if previousDate != currentDate {
                    // Insert date model if the dates are different
                    let dateModel = buildDateModel(date: model.date)
                    result.append(dateModel)
                }
            }
            // Append the current model to the result set
            result.append(model)
        }

        return OrderedSet(result.reversed())
    }
}
