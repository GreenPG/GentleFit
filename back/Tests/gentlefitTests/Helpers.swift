//
//  Helpers.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

@testable import gentlefit
import VaporTesting
import Fluent


func registerUser(
    _ app: Application,
    firstName: String = "Camille",
    lastName: String = "Dupont",
    email: String = "camille@example.com",
    password: String = "password"
) async throws -> NewUserDTO {
    var user: NewUserDTO?
    try await app.testing().test(
        .POST,
        "auth/register",
        beforeRequest:  { req in
            try req.content.encode(
                RegisterDTO(firstName: firstName, lastName: lastName, email: email, password: password)
            )
        },
        afterResponse: { res async throws in
            user = try res.content.decode(NewUserDTO.self)
        })
    guard let user else {
        throw Abort(.internalServerError)
    }
    return user
}

func registerAndLogin(
    _ app: Application,
    email: String = "camille@example.com"
) async throws -> (user: UserDTO, token: String) {
    _ = try await registerUser(app, email: email)
    var auth: AuthDTO?
    try await app.testing().test(
        .POST,
        "/auth/login",
        beforeRequest: { req in
            try req.content.encode(LoginDTO(email: email, password: "password"))
        },
        afterResponse: { res async throws in
            auth = try res.content.decode(AuthDTO.self)
        }
    )
    guard let auth else {
        throw Abort(.internalServerError)
    }
    return (auth.user, auth.token)
}

func isoDate(_ value: String) -> Date {
    let formatter = ISO8601DateFormatter()
    return formatter.date(from: value)!
}

func seedActivities(
    on db: any Database,
    userID: UUID,
    otherUserID: UUID
) async throws -> (cardioTypeID: UUID, yogaTypeID: UUID) {
    let cardioType = ActivityTypeModel(name: "cardio")
    let yogaType = ActivityTypeModel(name: "yoga")
    try await cardioType.save(on: db)
    try await yogaType.save(on: db)

    let cardioID = try cardioType.requireID()
    let yogaID = try yogaType.requireID()

    let running = ActivitySubtypeModel(name: "running", activityTypeID: cardioID)
    let hatha = ActivitySubtypeModel(name: "hatha", activityTypeID: yogaID)
    try await running.save(on: db)
    try await hatha.save(on: db)

    let runningID = try running.requireID()
    let hathaID = try hatha.requireID()
    print("cardio: \(cardioID)")
    print("running: \(runningID)")
    print("yoga: \(yogaID)")
    print("hatha: \(hathaID)")

    let activities = [
        ActivityModel(
            duration: 30,
            consumedCalories: 250,
            date: isoDate("2026-11-05T09:00:00Z"),
            activitySubtypeID: runningID,
        ),
        ActivityModel(
            duration: 60,
            consumedCalories: 180,
            date: isoDate("2026-11-15T14:00:00Z"),
            activitySubtypeID: hathaID,
        ),
        ActivityModel(
            duration: 45,
            consumedCalories: 400,
            date: isoDate("2026-11-20T22:00:00Z"),
            activitySubtypeID: runningID,
        ),
        ActivityModel(
            duration: 90,
            consumedCalories: 600,
            date: isoDate("2026-11-18T10:00:00Z"),
            activitySubtypeID: runningID,
        ),
    ]

    for i in 0..<activities.count {
        if i < activities.count - 1 {
            activities[i].$user.id = userID
        } else {
            activities[i].$user.id = otherUserID
        }
        try await activities[i].save(on: db)
    }

    return (runningID, hathaID)
}

func registerActivityType(_ app: Application, name: String = "Cardio") async throws -> ActivityTypeModel {
    let activityType = ActivityTypeModel(name: name)
    try await activityType.save(on: app.db)
    return activityType
}

func registerActivitySubtype(_ app: Application, subtypeName: String = "Running", typeName: String = "Cardio") async throws -> ActivitySubtypeModel {
    let activityType = try await registerActivityType(app)
    let activitySubtype = ActivitySubtypeModel(
        name: "Running",
        activityTypeID: try activityType.requireID()
    )
    try await activitySubtype.save(on: app.db)
    return activitySubtype
}

func registerHealthGoals(_ app: Application) async throws -> [HealthObjectiveModel] {
    let gainMass = HealthObjectiveModel(name: "Mass Gain")
    let weightLoss = HealthObjectiveModel(name: "Weight loss")

    try await gainMass.save(on: app.db)
    try await weightLoss.save(on: app.db)
    return [gainMass, weightLoss]
}

func registerDietaryPreferences(_ app: Application) async throws -> [FoodPreferenceModel] {
    let vege = FoodPreferenceModel(name: "Vegeterian")
    let noGluten = FoodPreferenceModel(name: "No Gluten")

    try await vege.save(on: app.db)
    try await noGluten.save(on: app.db)
    return [vege, noGluten]
}

func registerMeal(
    _ app: Application,
    userID: UUID,
    mealType: MealType = .lunch,
    foods: [FoodModel]
) async throws-> MealModel {
    let meal = MealModel(
        type: mealType.rawValue,
        date: Date(),
        userID: userID
    )

    try await meal.save(on: app.db)

    for food in foods {
        let pivot = try MealFoodModel(
            mealID: meal.requireID(),
            foodID: food.requireID(),
            quantity: 100,
            quantityType: "grams"
        )
        try await pivot.save(on: app.db)
    }
    return meal
}

func registerFood(
    _ app: Application,
    name: String =  "Potatoe",
    caloriesPer100g: Int = 100,
    proteinsPer100g: Int = 100,
    carbsPer100g: Int = 100,
    fatsPer100g: Int = 100,
) async throws -> FoodModel {
    let food = FoodModel(
        name: name,
        caloriesPer100g: caloriesPer100g,
        proteinsPer100g: proteinsPer100g,
        glucidsPer100g: carbsPer100g,
        fatsPer100g: fatsPer100g
    )

    try await food.save(on: app.db)

    return food
}

func seedFoods(_ app: Application) async throws -> (FoodModel, FoodModel) {
    let chicken = try await registerFood(
        app,
        name: "Chicken",
        caloriesPer100g: 165,
        proteinsPer100g: 31,
        carbsPer100g: 0,
        fatsPer100g: 3
    )
    let broccoli = try await registerFood(
        app,
        name: "Broccoli",
        caloriesPer100g: 34,
        proteinsPer100g: 3,
        carbsPer100g: 7,
        fatsPer100g: 0
    )

    return (chicken, broccoli)
}
