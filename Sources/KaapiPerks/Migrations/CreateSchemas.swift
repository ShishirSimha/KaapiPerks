import Fluent
import SQLKit
import Vapor

struct CreateSchemas: AsyncMigration {
    func prepare(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateSchemas requires an SQL database")
        }
        try await sql.raw("CREATE SCHEMA IF NOT EXISTS \"coffee_store\"").run()
    }

    func revert(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateSchemas requires an SQL database")
        }
        try await sql.raw("DROP SCHEMA IF EXISTS \"coffee_store\" CASCADE").run()
    }
}
