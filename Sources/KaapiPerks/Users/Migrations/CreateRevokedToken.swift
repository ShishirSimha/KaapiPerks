import Fluent
import SQLKit
import Vapor

struct CreateRevokedToken: AsyncMigration {
    func prepare(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateRevokedToken requires an SQL database")
        }
        try await sql.raw("""
            CREATE TABLE "coffee_store"."revoked_tokens" (
                "id"         UUID PRIMARY KEY,
                "token"      TEXT NOT NULL UNIQUE,
                "expires_at" TIMESTAMPTZ NOT NULL,
                "created_at" TIMESTAMPTZ
            )
            """).run()
    }

    func revert(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateRevokedToken requires an SQL database")
        }
        try await sql.raw(#"DROP TABLE IF EXISTS "coffee_store"."revoked_tokens""#).run()
    }
}
