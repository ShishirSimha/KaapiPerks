import Vapor

struct CreateWalletDTO: Content {
    var currency: String?
}

struct WalletResponseDTO: Content {
    var id: UUID
    var userId: UUID
    var balance: Decimal
    var currency: String
    var createdAt: Date?
    var updatedAt: Date?
    
    init(wallet: Wallet) throws {
        self.id = try wallet.requireID()
        self.userId = wallet.$user.id
        self.balance = wallet.balance
        self.currency = wallet.currency
        self.createdAt = wallet.createdAt
        self.updatedAt = wallet.updatedAt
    }
}

struct TopUpWalletDTO: Content {
    var amount: Decimal
    var description: String?
}

struct WalletTransactionResponseDTO: Content {
    var id: UUID
    var transactionId: String
    var type: String
    var amount: Decimal
    var balanceAfter: Decimal
    var description: String
    var referenceId: String?
    var referenceType: String?
    var status: String
    var createdAt: Date?
    
    init(transaction: WalletTransaction) throws {
        self.id = try transaction.requireID()
        self.transactionId = transaction.transactionId
        self.type = transaction.type.rawValue
        self.amount = transaction.amount
        self.balanceAfter = transaction.balanceAfter
        self.description = transaction.description
        self.referenceId = transaction.referenceId
        self.referenceType = transaction.referenceType
        self.status = transaction.status.rawValue
        self.createdAt = transaction.createdAt
    }
}
