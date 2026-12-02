import Fluent
import FluentMySQLDriver
import FluentSQLiteDriver
import JWT
import NIOSSL
import Vapor

/// configures your application
func configure(_ app: Application) async throws {
    app.http.server.configuration.port = 8081
    app.http.server.configuration.hostname = "0.0.0.0"
    if let jwtKey = Environment.get("JWT_KEY") {
        app.jwt.signers.use(.hs256(key: jwtKey))
    }
    // uncomment to serve files from /Public folder
    app.middleware
        .use(FileMiddleware(publicDirectory: app.directory.publicDirectory, defaultFile: "index.html"))
    if app.environment == .testing {
        app.databases.use(.sqlite(.memory), as: .sqlite)
    } else {
        app.databases.use(DatabaseConfigurationFactory.mysql(
            hostname: Environment.get("DATABASE_HOST") ?? "localhost",
            port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? MySQLConfiguration.ianaPortNumber,
            username: Environment.get("DATABASE_USERNAME") ?? "vapor_username",
            password: Environment.get("DATABASE_PASSWORD") ?? "vapor_password",
            database: Environment.get("DATABASE_NAME") ?? "vapor_database"
        ), as: .mysql)
    }

    // Référentiels
    app.migrations.add(CreateHealthObjective())
    app.migrations.add(CreateFoodPreference())
    app.migrations.add(CreateActivityType())
    app.migrations.add(CreateFood())

    // Entités principales
    app.migrations.add(CreateUser())
    app.migrations.add(CreateActivitySubtype())

    // Dépendances User
    app.migrations.add(CreateActivityGoal())
    app.migrations.add(CreateActivity())
    app.migrations.add(CreateWeeklyObjective())
    app.migrations.add(CreateMeal())
    app.migrations.add(CreateDailyNutritionalTarget())
    app.migrations.add(CreateWeightEntry())

    // Tables pivots
    app.migrations.add(CreateUserFoodPreference())
    app.migrations.add(CreateMealFood())

    // register routes
    try routes(app)
}
