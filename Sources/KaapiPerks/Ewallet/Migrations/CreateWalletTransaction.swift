import Fluent
import SQLKit
import Vapor

struct CreateWalletTransaction: AsyncMigration {
    func prepare(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateWalletTransaction requires an SQL database")
        }
        try await sql.raw("""
            CREATE TABLE "coffee_store"."wallet_transactions" (
                "id"              UUID PRIMARY KEY,
                "wallet_id"       UUID NOT NULL REFERENCES "coffee_store"."wallets" ("id") ON DELETE CASCADE,
                "transaction_id"  TEXT NOT NULL UNIQUE,
                "type"            TEXT NOT NULL,
                "amount"          NUMERIC NOT NULL,
                "balance_after"   NUMERIC NOT NULL,
                "description"     TEXT NOT NULL,
                "reference_id"    TEXT,
                "reference_type"  TEXT,
                "status"          TEXT NOT NULL,
                "created_at"      TIMESTAMPTZ
            )
            """).run()
    }

    func revert(on database: any Database) async throws {
        guard let sql = database as? any SQLDatabase else {
            throw Abort(.internalServerError, reason: "CreateWalletTransaction requires an SQL database")
        }
        try await sql.raw(#"DROP TABLE IF EXISTS "coffee_store"."wallet_transactions""#).run()
    }
}
