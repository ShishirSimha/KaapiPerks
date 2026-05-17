import Vapor
import Fluent
import JWT

struct UserAuthenticator: AsyncBearerAuthenticator {
    typealias User = KaapiPerks.User // Need to disambiguate or just return the User model

    func authenticate(
        bearer: BearerAuthorization,
        for request: Request
    ) async throws {
        // 1. Verify JWT payload
        let payload = try request.jwt.verify(bearer.token, as: UserPayload.self)
        
        // 2. Check if token is revoked
        let isRevoked = try await RevokedToken.query(on: request.db)
            .filter(\.$token == bearer.token)
            .first() != nil
            
        if isRevoked {
            throw Abort(.unauthorized, reason: "Token has been revoked.")
        }
        
        // 3. Fetch user from database
        guard let userId = UUID(uuidString: payload.subject.value),
              let user = try await KaapiPerks.User.find(userId, on: request.db) else {
            throw Abort(.unauthorized, reason: "User not found.")
        }
        
        // 4. Set the authenticated user
        request.auth.login(user)
    }
}
