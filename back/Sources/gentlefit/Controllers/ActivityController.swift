//
//  ActivityController.swift
//  gentlefit
//
//  Created by Apprenant76 on 02/12/2026.
//

import Fluent
import Foundation
import JWT
import Vapor

struct ActivityController: RouteCollection {
    enum SortBy: String, Decodable {
        case date
        case duration
        case type
    }

    enum SortOrder: String, Decodable {
        case asc
        case desc
    }

    struct ActivitiesQueryDTO: Decodable {
        let activitySubTypeID: UUID?
        let minDuration: Int?
        let startDate: String?
        let endDate: String?
        let sortBy: SortBy?
        let order: SortOrder?
    }

    func boot(routes: any RoutesBuilder) throws {
        let activities = routes
            .grouped("activities")
            .grouped(JWTMiddleware())

        activities.get(use: getActivities)
        activities.post(use: createActivity)
        activities.get("subtypes", use: getActivitySubTypes)
    }

    func getActivities(req: Request) async throws -> [ActivityDTO] {
        let payload = try req.auth.require(UserPayload.self)
        let query = try req.query.decode(ActivitiesQueryDTO.self)

        var activitiesQuery = ActivityModel.query(on: req.db)
            .filter(\.$user.$id == payload.id)
            .with(\.$activitySubtype)

        if let activitySubTypeID = query.activitySubTypeID {
            activitiesQuery = activitiesQuery.filter(\.$activitySubtype.$id == activitySubTypeID)
        }

        if let minDuration = query.minDuration {
            activitiesQuery = activitiesQuery.filter(\.$duration >= minDuration)
        }

        if let startDateString = query.startDate {
            let startDate = try Self.parseDate(startDateString, parameterName: "startDate")
            activitiesQuery = activitiesQuery.filter(\.$date >= startDate)
        }

        if let endDateString = query.endDate {
            let endDate = try Self.parseDate(endDateString, parameterName: "endDate")
            let nextDay = endDate.addingTimeInterval(86_400)
            activitiesQuery = activitiesQuery.filter(\.$date < nextDay)
        }

        let direction: DatabaseQuery.Sort.Direction = (query.order ?? .desc) == .asc ? .ascending : .descending
        switch query.sortBy ?? .date {
        case .date:
            activitiesQuery = activitiesQuery.sort(\.$date, direction)
        case .duration:
            activitiesQuery = activitiesQuery.sort(\.$duration, direction)
        case .type:
            activitiesQuery = activitiesQuery
                .join(ActivitySubtypeModel.self, on: \ActivityModel.$activitySubtype.$id == \ActivitySubtypeModel.$id)
                .sort(ActivitySubtypeModel.self, \.$name, direction)
        }

        let activities = try await activitiesQuery.all()
        return activities.map { $0.toDTO() }
    }

    private static func parseDate(_ value: String, parameterName: String) throws -> Date {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        guard value.range(of: #"^\d{4}-\d{2}-\d{2}$"#, options: .regularExpression) != nil,
              let date = formatter.date(from: value) else {
            throw Abort(.badRequest, reason: "Invalid \(parameterName) format. Expected YYYY-MM-DD")
        }
        return date
    }

    func getActivitySubTypes(req: Request) async throws -> [ActivitySubTypeDTO] {
        let subtypes = try await ActivitySubtypeModel
            .query(on: req.db)
            .with(\.$activityType)
            .all()
            .map( { $0.toDTO()} )
        return subtypes
    }

    func createActivity(req: Request) async throws -> Response {
        let payload = try req.auth.require(UserPayload.self)
        guard let _ = try await UserModel.find(payload.id, on: req.db) else {
            throw Abort(.notFound, reason: "User doesn't exist")
        }
        let newActivityDTO = try req.content.decode(CreateActivityDTO.self)
        guard let _ = try await ActivitySubtypeModel.find(newActivityDTO.activitySubTypeID, on: req.db) else {
            throw Abort(.badRequest, reason: "Activity subtype doesn't exist")
        }
        guard newActivityDTO.caloriesBurnt >= 0 else {
            throw Abort(.badRequest, reason: "caloriesBurnt must be strictly positive")
        }
        guard newActivityDTO.durationSeconds >= 0 else {
            throw Abort(.badRequest, reason: "durationInSeconds must be strictly positive")
        }

        let activityToCreate = newActivityDTO.toModel()
        activityToCreate.$user.id = payload.id

        try await activityToCreate.save(on: req.db)

        return try await activityToCreate.toDTO().encodeResponse(status: .created, for: req)
    }
}
