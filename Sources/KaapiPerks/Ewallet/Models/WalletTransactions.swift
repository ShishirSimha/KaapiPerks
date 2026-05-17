import Fluent
import Vapor

enum TransactionType: String, Codable {
    case credit  // Rewards, refunds, top-ups
    case debit  // Order payments, withdrawals
}

enum TransactionStatus: String, Codable {
    case pending
    case completed
    case failed
    case refunded
}

final class WalletTransaction: Model, @unchecked Sendable {
    static let schema = "wallet_transactions"
    static let space = "coffee_store"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "wallet_id")
    var wallet: Wallet

    @Field(key: "transaction_id")
    var transactionId: String  // Unique public ID (e.g., WTX-20260517-ABC123)

    @Enum(key: "type")
    var type: TransactionType

    @Field(key: "amount")
    var amount: Decimal

    @Field(key: "balance_after")
    var balanceAfter: Decimal

    @Field(key: "description")
    var description: String

    @Field(key: "reference_id")
    var referenceId: String?  // Optional link to Order ID, Razorpay payment ID, etc.

    @Field(key: "reference_type")
    var referenceType: String?  // e.g., "order", "reward", "refund"

    @Enum(key: "status")
    var status: TransactionStatus

    @Timestamp(key: "created_at", on: .create)
    var createdAt: Date?

    init() {}

    init(
        walletID: UUID,
        type: TransactionType,
        amount: Decimal,
        balanceAfter: Decimal,
        description: String,
        referenceId: String? = nil,
        referenceType: String? = nil
    ) {
        self.$wallet.id = walletID
        self.type = type
        self.amount = amount
        self.balanceAfter = balanceAfter
        self.description = description
        self.referenceId = referenceId
        self.referenceType = referenceType
        self.status = .completed
        self.transactionId = WalletTransaction.generateTransactionID()
    }

    static func generateTransactionID() -> String {
        let date = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let dateStr = formatter.string(from: date)

        let randomPart = String(
            (0..<6).map { _ in
                "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ".randomElement()!
            })

        return "WTX-\(dateStr)-\(randomPart)"
    }
}
