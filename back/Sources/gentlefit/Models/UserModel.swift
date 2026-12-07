//
//  UserModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class UserModel: Model, Content, @unchecked Sendable {
    static let schema = "users"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "first_name")
    var firstName: String

    @Field(key: "last_name")
    var lastName: String

    @Field(key: "email")
    var email: String

    @Field(key: "password_hash")
    var password: String

    @OptionalField(key: "height")
    var height: Int?

    @OptionalField(key: "gender")
    var gender: String?

    @OptionalParent(key: "health_objective_id")
    var healthObjective: HealthObjectiveModel?

    @Siblings(through: UserFoodPreferenceModel.self, from: \.$user, to: \.$foodPreference)
    var foodPreferences: [FoodPreferenceModel]

    @Children(for: \.$user)
    var activityGoals: [ActivityGoalModel]

    @Children(for: \.$user)
    var activities: [ActivityModel]

    @Children(for: \.$user)
    var weeklyObjectives: [WeeklyObjectiveModel]

    @Children(for: \.$user)
    var meals: [MealModel]

    @Children(for: \.$user)
    var dailyNutritionalTargets: [DailyNutritionalTargetModel]

    @Children(for: \.$user)
    var weightEntries: [WeightEntryModel]

    init() {}

    init(id: UUID? = nil, firstName: String, lastName: String, email: String, password_hash: String, height: Int? = nil, gender: String? = nil, healthObjectiveID: HealthObjectiveModel.IDValue? = nil) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.password = password_hash
        self.height = height
        self.gender = gender
        self.$healthObjective.id = healthObjectiveID
    }
}

extension UserModel {
    func toDTO() throws -> UserDTO {
        try UserDTO(
            id: id,
            firstName: firstName,
            lastName: lastName,
            email: email,
            height: height,
            weight: weightEntries
                .sorted { ($0.createdAt ?? .distantPast) < ($1.createdAt ?? .distantPast) }
                .last?.weight,
            gender: gender,
            healthGoal: healthObjective?.toDTO() ?? nil,
            dietaryPreferences: foodPreferences.compactMap { try $0.toDTO() }
        )
    }

    func toNewUserDTO() -> NewUserDTO {
        NewUserDTO(id: id, firstName: firstName, lastName: lastName
                   , email: email)
    }
}
