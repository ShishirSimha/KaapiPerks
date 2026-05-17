import Vapor
import JWT

struct UserPayload: JWTPayload, Authenticatable {
    // Maps to the `sub` claim which identifies the user
    var subject: SubjectClaim
    // Maps to the `exp` claim which identifies when the token expires
    var expiration: ExpirationClaim
    
    // You can add more claims as needed
    // var email: String

    enum CodingKeys: String, CodingKey {
        case subject = "sub"
        case expiration = "exp"
    }

    func verify(using signer: JWTSigner) throws {
        try self.expiration.verifyNotExpired()
    }
}
