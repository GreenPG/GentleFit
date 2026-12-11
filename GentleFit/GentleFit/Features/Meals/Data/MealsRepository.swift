//
//  MealsRepositoryProtocol.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//


import Foundation

protocol MealsRepositoryProtocol {
    func fetchMeals(for date: Date) async throws -> [MealModel]
    /// Une requête vide renvoie tout le catalogue.
    func searchFoods(matching query: String) async throws -> [FoodModel]
    func createFood(_ food: FoodModel) async throws
    func addMeal(_ meal: MealModel, on date: Date) async throws
}

final class MealRepository {

    private let mealsUrl = "/meals"
    private let foodsUrl = "/foods"

    func fetchMeals(for date: Date) async throws -> [MealModel] {
        let data = try await WebService.shared.apiCall(
            url: "\(WebService.url)\(mealsUrl)",
            method: .get,
            queryParams: ["date": date.ISO8601Format()],
            responseType: [MealDTO].self,
            token: KeychainManager.get("jwttoken")
        )

        return data.map( { $0.toModel() })
    }

    func searchFoods(matching query: String?) async throws -> [FoodItemModel] {
        var queryParams: [String: String]?
        if let query {
            queryParams = ["search": query]
        }
        let data = try await WebService.shared.apiCall(
            url: "\(WebService.url)\(foodsUrl)",
            method: .get,
            queryParams: queryParams,
            responseType: [FoodItemDTO].self,
            token: KeychainManager.get("jwttoken")
        )

        return data.map( {$0.toModel()} )
    }

    func createFood(_ food: FoodItemModel) async throws {
        let _ = try await WebService.shared.apiCall(
            url: "\(WebService.url)\(foodsUrl)",
            method: .post,
            responseType: FoodDTO.self,
            body: food.toCreateDTO(),
            token: KeychainManager.get("jwttoken")
        )
    }

    func addMeal(_ meal: CreateMealDTO) async throws {
        let _ = try await WebService.shared.apiCall(
            url: "\(WebService.url)\(mealsUrl)",
            method: .post,
            responseType: MealDTO.self,
            body: meal,
            token: KeychainManager.get("jwttoken")
        )
    }
}
