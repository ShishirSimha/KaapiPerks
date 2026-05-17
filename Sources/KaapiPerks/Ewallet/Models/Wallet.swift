import Fluent
import Vapor

final class Wallet: Model, @unchecked Sendable {
    static let schema = "wallets"
    static let space = "coffee_store"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "user_id")
    var user: User

    @Field(key: "balance")
    var balance: Decimal

    @Field(key: "currency")
    var currency: String  // e.g., "INR"

    @Timestamp(key: "created_at", on: .create)
    var createdAt: Date?

    @Timestamp(key: "updated_at", on: .update)
    var updatedAt: Date?

    init() {}

    init(userID: UUID, currency: String = "INR") {
        self.$user.id = userID
        self.balance = 0.0
        self.currency = currency
    }

    // Helper to safely add/subtract balance
    func addAmount(_ amount: Decimal) {
        self.balance += amount
    }

    func subtractAmount(_ amount: Decimal) throws {
        guard self.balance >= amount else {
            throw Abort(.badRequest, reason: "Insufficient wallet balance")
        }
        self.balance -= amount
    }
}
