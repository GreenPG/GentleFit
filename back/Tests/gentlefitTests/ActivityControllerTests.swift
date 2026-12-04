//
//  ActivityControllerTests.swift
//  gentlefit
//
//  Created by Apprenant76 on 02/12/2026.
//

@testable import gentlefit
import Fluent
import Foundation
import Testing
import VaporTesting

@Suite("ActivityController tests", .serialized)
struct ActivityControllerTests {
    private func withApp(_ test: (Application) async throws -> Void) async throws {
        setenv("JWT_KEY", "test-secret-key", 1)
        let app = try await Application.make(.testing)
        do {
            try await configure(app)
            try await app.autoMigrate()
            try await test(app)
            try await app.autoRevert()
        } catch {
            try? await app.autoRevert()
            try await app.asyncShutdown()
            throw error
        }
        try await app.asyncShutdown()
    }

    private func registerAndLogin(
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

    private func isoDate(_ value: String) -> Date {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: value)!
    }

    private func seedActivities(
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

    @Test("GET /activities without token returns Unauthorized")
    func testGetActivitiesWithoutTokenReturnsUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(
                .GET,
                "/activities",
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("GET /activities returns empty list when user has no activities")
    func testGetActivitiesEmptyList() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .GET,
                "/activities",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activities = try res.content.decode([ActivityDTO].self)
                    #expect(activities.isEmpty)
                }
            )
        }
    }

    @Test("GET /activities returns only current user's activities sorted by date desc by default")
    func testGetActivitiesDefaultSortAndUserIsolation() async throws {
        try await withApp { app in
            let (user, token) = try await registerAndLogin(app, email: "camille@example.com")
            let (otherUser, _) = try await registerAndLogin(app, email: "other@example.com")
            let userID = user.id!
            let (runningID, _) = try await seedActivities(on: app.db, userID: userID, otherUserID: otherUser.id!)

            try await app.testing().test(
                .GET,
                "/activities",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activities = try res.content.decode([ActivityDTO].self)
                    #expect(activities.count == 3)
                    #expect(activities.allSatisfy { $0.userID == userID })
                    #expect(activities[0].durationInSeconds == 45)
                    #expect(activities[0].caloriesBurnt == 400)
                    #expect(activities[0].activitySubTypeID == runningID)
                    #expect(activities[0].activityName == "running")
                    #expect(activities[1].durationInSeconds == 60)
                    #expect(activities[1].activityName == "hatha")
                    #expect(activities[2].durationInSeconds == 30)
                }
            )
        }
    }

    @Test("GET /activities filters by activityType and minDuration")
    func testGetActivitiesFiltersByTypeAndMinDuration() async throws {
        try await withApp { app in
            let (user, token) = try await registerAndLogin(app, email: "camille@example.com")
            let (otherUser, _) = try await registerAndLogin(app, email: "other@example.com")
            let (runningID, _) = try await seedActivities(on: app.db, userID: user.id!, otherUserID: otherUser.id!)

            try await app.testing().test(
                .GET,
                "/activities?activitySubTypeID=\(runningID)&minDuration=40",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activities = try res.content.decode([ActivityDTO].self)
                    #expect(activities.count == 1)
                    #expect(activities[0].activitySubTypeID == runningID)
                    #expect(activities[0].durationInSeconds == 45)
                }
            )
        }
    }

    @Test("GET /activities filters by startDate and inclusive endDate")
    func testGetActivitiesFiltersByDateRange() async throws {
        try await withApp { app in
            let (user, token) = try await registerAndLogin(app, email: "camille@example.com")
            let (otherUser, _) = try await registerAndLogin(app, email: "other@example.com")
            _ = try await seedActivities(on: app.db, userID: user.id!, otherUserID: otherUser.id!)

            try await app.testing().test(
                .GET,
                "/activities?startDate=2026-11-10&endDate=2026-11-20",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activities = try res.content.decode([ActivityDTO].self)
                    #expect(activities.count == 2)
                    #expect(activities[0].durationInSeconds == 45)
                    #expect(activities[1].durationInSeconds == 60)
                }
            )
        }
    }

    @Test("GET /activities with invalid startDate returns BadRequest")
    func testGetActivitiesInvalidStartDate() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .GET,
                "/activities?startDate=invalid-date",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("GET /activities with invalid endDate returns BadRequest")
    func testGetActivitiesInvalidEndDate() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .GET,
                "/activities?endDate=2026/11/20",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("GET /activities supports sorting by date, duration, and type in asc and desc order")
    func testGetActivitiesSorting() async throws {
        try await withApp { app in
            let (user, token) = try await registerAndLogin(app, email: "camille@example.com")
            let (otherUser, _) = try await registerAndLogin(app, email: "other@example.com")
            let (cardioID, yogaID) = try await seedActivities(on: app.db, userID: user.id!, otherUserID: otherUser.id!)

            // sortBy=date&order=asc
            try await app.testing().test(
                .GET,
                "/activities?sortBy=date&order=asc",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activities = try res.content.decode([ActivityDTO].self)
                    #expect(activities.map(\.durationInSeconds) == [30, 60, 45])
                }
            )

            // sortBy=duration&order=asc
            try await app.testing().test(
                .GET,
                "/activities?sortBy=duration&order=asc",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activities = try res.content.decode([ActivityDTO].self)
                    #expect(activities.map(\.durationInSeconds) == [30, 45, 60])
                }
            )

            // sortBy=duration&order=desc
            try await app.testing().test(
                .GET,
                "/activities?sortBy=duration&order=desc",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activities = try res.content.decode([ActivityDTO].self)
                    #expect(activities.map(\.durationInSeconds) == [60, 45, 30])
                }
            )

            // sortBy=type&order=asc ("hatha" before "running")
            try await app.testing().test(
                .GET,
                "/activities?sortBy=type&order=asc",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activities = try res.content.decode([ActivityDTO].self)
                    #expect(activities[0].activitySubTypeID == yogaID)
                    #expect(activities[1].activitySubTypeID == cardioID)
                    #expect(activities[2].activitySubTypeID == cardioID)
                }
            )

            // sortBy=type&order=desc ("running" before "hatha")
            try await app.testing().test(
                .GET,
                "/activities?sortBy=type&order=desc",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let activities = try res.content.decode([ActivityDTO].self)
                    #expect(activities[0].activitySubTypeID == cardioID)
                    #expect(activities[1].activitySubTypeID == cardioID)
                    #expect(activities[2].activitySubTypeID == yogaID)
                }
            )
        }
    }

    @Test("GET /activities with invalid sortBy returns BadRequest")
    func testGetActivitiesInvalidSortBy() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .GET,
                "/activities?sortBy=calories",
                headers: ["Authorization": "Bearer \(token)"],
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("GET /activities/subtypes return OK")
    func testGetActivititiesSubtypes() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)
            let activitySubType = try await registerActivitySubtype(app)

            try await app
                .testing()
                .test(
                    .GET,
                    "/activities/subtypes",
                    beforeRequest: { req in
                        req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    },
                    afterResponse: { res async throws in
                        #expect(res.status == .ok)
                        let data = try res.content.decode([ActivitySubTypeDTO].self)
                        #expect(data.count == 1)
                        #expect(data[0].id == activitySubType.id)
                        #expect(data[0].name == activitySubType.name)
                        #expect(data[0].activityTypeID == activitySubType.$activityType.id)
                    }
                )
        }
    }

    @Test("GET /activities/subtypes without token return Unauthorized")
    func testGetActivititiesSubtypesWithoutToken() async throws {
        try await withApp { app in

            try await app
                .testing()
                .test(
                    .GET,
                    "/activities/subtypes",
                    afterResponse: { res async throws in
                        #expect(res.status == .unauthorized)
                    }
                )
        }
    }

    @Test("POST /activities returns Created")
    func testPostActivitiesReturnsCreated() async throws {
        try await withApp { app in
            let authDTO = try await registerAndLogin(app)
            let activitySubtype = try await registerActivitySubtype(app)
            let date = Date()

            try await app.testing().test(
                .POST,
                "activities",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: authDTO.token)
                    try req.content.encode(CreateActivityDTO(
                        activitySubTypeID: activitySubtype.requireID(),
                        durationSeconds: 300,
                        caloriesBurnt: 200,
                        activityDate: date
                    ))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .created)
                    let activity = try res.content.decode(ActivityDTO.self)
                    #expect(activity.id != nil)
                    #expect(activity.userID == authDTO.user.id)
                    #expect(activity.activitySubTypeID == activitySubtype.id)
                    #expect(activity.durationInSeconds == 300)
                    #expect(activity.caloriesBurnt == 200)
                    #expect(
                        Calendar.current
                            .compare(
                                activity.activityDate,
                                to: date,
                                toGranularity: .second
                            ) == .orderedSame)
                }
            )
        }
    }

    @Test("POST /activities without token returns Unauthorized")
    func testPostActivitiesWithoutTokenReturnsUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(
                .POST,
                "activities",
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("POST /activities with invalid activity subtype id returns bad request")
    func testPostActivitiesWithInvalidActivitySubtypeIDReturnsBadRequest() async throws {
        try await withApp { app in
            let authDTO = try await registerAndLogin(app)
            let date = Date()

            try await app.testing().test(
                .POST,
                "activities",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: authDTO.token)
                    try req.content.encode(CreateActivityDTO(
                        activitySubTypeID: UUID(),
                        durationSeconds: 300,
                        caloriesBurnt: 200,
                        activityDate: date
                    ))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("POST /activities with invalid duration returns bad request")
    func testPostActivitiesWithInvalidDurationReturnsBadRequest() async throws {
        try await withApp { app in
            let authDTO = try await registerAndLogin(app)
            let activitySubtype = try await registerActivitySubtype(app)
            let date = Date()

            try await app.testing().test(
                .POST,
                "activities",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: authDTO.token)
                    try req.content.encode(CreateActivityDTO(
                        activitySubTypeID: activitySubtype.requireID(),
                        durationSeconds: -300,
                        caloriesBurnt: 200,
                        activityDate: date
                    ))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("POST /activities with invalid burnt calories returns bad request")
    func testPostActivitiesWithInvalidBurntCaloriesReturnsBadRequest() async throws {
        try await withApp { app in
            let authDTO = try await registerAndLogin(app)
            let activitySubtype = try await registerActivitySubtype(app)
            let date = Date()

            try await app.testing().test(
                .POST,
                "activities",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: authDTO.token)
                    try req.content.encode(CreateActivityDTO(
                        activitySubTypeID: activitySubtype.requireID(),
                        durationSeconds: 300,
                        caloriesBurnt: -200,
                        activityDate: date
                    ))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }
}
