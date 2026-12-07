//
//  FoodPreferenceModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class FoodPreferenceModel: Model, Content, @unchecked Sendable {
    static let schema = "food_preferences"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String

    @Siblings(through: UserFoodPreferenceModel.self, from: \.$foodPreference, to: \.$user)
    var users: [UserModel]

    init() {}

    init(id: UUID? = nil, name: String) {
        self.id = id
        self.name = name
    }
}

extension FoodPreferenceModel {
    func toDTO() -> DietaryPreferenceDTO? {
        guard let id else { return nil }
        return DietaryPreferenceDTO(id: id, name: name)
    }
}
