import Fluent
import Vapor

func routes(_ app: Application) throws {
    try app.routes.register(collection: AuthController())
    try app.routes.register(collection: ActivityController())
    try app.routes.register(collection: UsersController())
    try app.routes.register(collection: TrackingController())
    try app.routes.register(collection: HealthGoalsController())
    try app.routes.register(collection: DietaryPreferencesController())
    try app.routes.register(collection: MealController())
    try app.routes.register(collection: FoodController())
}
