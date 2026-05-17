import Fluent
import SQLKit
import Vapor

struct CreateWallet: AsyncMigration {
    func prepare(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateWallet requires an SQL database")
        }
        try await sql.raw("""
            CREATE TABLE "coffee_store"."wallets" (
                "id"         UUID PRIMARY KEY,
                "user_id"    UUID NOT NULL REFERENCES "coffee_store"."users" ("id") ON DELETE CASCADE,
                "balance"    NUMERIC NOT NULL DEFAULT 0,
                "currency"   TEXT NOT NULL DEFAULT 'INR',
                "created_at" TIMESTAMPTZ,
                "updated_at" TIMESTAMPTZ
            )
            """).run()
    }

    func revert(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateWallet requires an SQL database")
        }
        try await sql.raw(#"DROP TABLE IF EXISTS "coffee_store"."wallets""#).run()
    }
}
