//
//  UserFoodPreferencesModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class UserFoodPreferenceModel: Model, @unchecked Sendable {
    static let schema = "user_food_preferences"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "food_preference_id")
    var foodPreference: FoodPreferenceModel

    @Parent(key: "user_id")
    var user: UserModel

    init() {}

    init(id: UUID? = nil, foodPreferenceID: FoodPreferenceModel.IDValue, userID: UserModel.IDValue) {
        self.id = id
        self.$foodPreference.id = foodPreferenceID
        self.$user.id = userID
    }
}
