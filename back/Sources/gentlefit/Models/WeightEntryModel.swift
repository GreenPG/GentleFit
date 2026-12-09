//
//  WeightEntryModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class WeightEntryModel: Model, Content, @unchecked Sendable {
    static let schema = "weight_entries"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "weight")
    var weight: Double

    @Timestamp(key: "created_at", on: .create)
    var createdAt: Date?

    @Parent(key: "user_id")
    var user: UserModel

    init() {}

    init(id: UUID? = nil, weight: Double, userID: UserModel.IDValue) {
        self.id = id
        self.weight = weight
        self.$user.id = userID
    }
}

extension WeightEntryModel {
    func toDTO() -> WeightLogEntryDTO {
        WeightLogEntryDTO(
            id: id,
            weight: weight,
            loggedAt: createdAt
        )
    }
}
