import Vapor
import Fluent

struct EwalletController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let ewallet = routes.grouped("ewallet")
        
        let protected = ewallet.grouped(UserAuthenticator())
        
        // GET /ewallet
        protected.get(use: getWallet)
        
        // POST /ewallet
        protected.post(use: createWallet)
        
        // POST /ewallet/topup
        protected.post("topup", use: topUpWallet)
        
        // GET /ewallet/transactions
        protected.get("transactions", use: getTransactions)
    }
    
    func getWallet(req: Request) async throws -> WalletResponseDTO {
        let user = try req.auth.require(KaapiPerks.User.self)
        let userId = try user.requireID()
        
        guard let wallet = try await Wallet.query(on: req.db)
            .filter(\.$user.$id == userId)
            .first() else {
            throw Abort(.notFound, reason: "Wallet not found")
        }
        
        return try WalletResponseDTO(wallet: wallet)
    }
    
    func createWallet(req: Request) async throws -> WalletResponseDTO {
        let user = try req.auth.require(KaapiPerks.User.self)
        let userId = try user.requireID()
        
        // Check if wallet already exists
        if let _ = try await Wallet.query(on: req.db).filter(\.$user.$id == userId).first() {
            throw Abort(.conflict, reason: "Wallet already exists for this user")
        }
        
        let dto = try? req.content.decode(CreateWalletDTO.self)
        
        let wallet = Wallet(userID: userId, currency: dto?.currency ?? "INR")
        try await wallet.save(on: req.db)
        
        return try WalletResponseDTO(wallet: wallet)
    }
    
    func topUpWallet(req: Request) async throws -> WalletResponseDTO {
        let user = try req.auth.require(KaapiPerks.User.self)
        let userId = try user.requireID()
        
        let topUpDTO = try req.content.decode(TopUpWalletDTO.self)
        guard topUpDTO.amount > 0 else {
            throw Abort(.badRequest, reason: "Top up amount must be positive")
        }
        
        guard let wallet = try await Wallet.query(on: req.db)
            .filter(\.$user.$id == userId)
            .first() else {
            throw Abort(.notFound, reason: "Wallet not found")
        }
        
        wallet.addAmount(topUpDTO.amount)
        try await wallet.save(on: req.db)
        
        let transaction = WalletTransaction(
            walletID: try wallet.requireID(),
            type: .credit,
            amount: topUpDTO.amount,
            balanceAfter: wallet.balance,
            description: topUpDTO.description ?? "Wallet top-up",
            referenceType: "topup"
        )
        try await transaction.save(on: req.db)
        
        return try WalletResponseDTO(wallet: wallet)
    }
    
    func getTransactions(req: Request) async throws -> [WalletTransactionResponseDTO] {
        let user = try req.auth.require(KaapiPerks.User.self)
        let userId = try user.requireID()
        
        guard let wallet = try await Wallet.query(on: req.db)
            .filter(\.$user.$id == userId)
            .first() else {
            throw Abort(.notFound, reason: "Wallet not found")
        }
        
        let walletId = try wallet.requireID()
        
        let transactions = try await WalletTransaction.query(on: req.db)
            .filter(\.$wallet.$id == walletId)
            .sort(\.$createdAt, .descending)
            .all()
            
        return try transactions.map { try WalletTransactionResponseDTO(transaction: $0) }
    }
}
