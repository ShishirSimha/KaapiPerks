import Fluent
import SQLKit
import Vapor

struct CreateUser: AsyncMigration {
    func prepare(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateUser requires an SQL database")
        }
        try await sql.raw("""
            CREATE TABLE "coffee_store"."users" (
                "id"           UUID PRIMARY KEY,
                "name"         TEXT NOT NULL,
                "email"        TEXT NOT NULL UNIQUE,
                "password_hash" TEXT NOT NULL,
                "created_at"   TIMESTAMPTZ,
                "updated_at"   TIMESTAMPTZ
            )
            """).run()
    }

    func revert(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateUser requires an SQL database")
        }
        try await sql.raw(#"DROP TABLE IF EXISTS "coffee_store"."users""#).run()
    }
}
