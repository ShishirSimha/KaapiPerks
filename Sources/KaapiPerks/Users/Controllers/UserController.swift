import Fluent
import JWT
import Vapor

struct UserController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let users = routes.grouped("users")

        users.post("signup", use: signup)
        users.post("login", use: login)

        // Protected routes
        let protected = users.grouped(UserAuthenticator())
        protected.post("logout", use: logout)
        protected.get("me", use: me)
    }

    // POST /users/signup
    func signup(req: Request) async throws -> UserResponseDTO {
        try SignupDTO.validate(content: req)
        let signupDTO = try req.content.decode(SignupDTO.self)

        // Hash password
        let passwordHash = try Bcrypt.hash(signupDTO.password)

        let user = User(
            name: signupDTO.name,
            email: signupDTO.email,
            passwordHash: passwordHash
        )

        try await user.save(on: req.db)

        return try UserResponseDTO(user: user)
    }

    // POST /users/login
    func login(req: Request) async throws -> TokenResponseDTO {
        let loginDTO = try req.content.decode(LoginDTO.self)

        guard
            let user = try await User.query(on: req.db)
                .filter(\.$email == loginDTO.email)
                .first()
        else {
            throw Abort(.unauthorized, reason: "Invalid email or password.")
        }

        let isVerified = try Bcrypt.verify(loginDTO.password, created: user.passwordHash)
        guard isVerified else {
            throw Abort(.unauthorized, reason: "Invalid email or password.")
        }

        // Generate JWT token
        let payload = try UserPayload(
            subject: SubjectClaim(value: user.requireID().uuidString),
            expiration: ExpirationClaim(value: Date().addingTimeInterval(60 * 60 * 24))  // 24 hours
        )

        let token = try req.jwt.sign(payload)

        return TokenResponseDTO(token: token)
    }

    // POST /users/logout
    func logout(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(KaapiPerks.User.self)

        // Extract token to revoke it
        guard let bearer = req.headers.bearerAuthorization else {
            throw Abort(.unauthorized)
        }

        // In a real application, you might want to decode the expiration from the token
        // to set the precise expiry in the revoked tokens table to keep it clean.
        let payload = try req.jwt.verify(bearer.token, as: UserPayload.self)

        let revokedToken = RevokedToken(
            token: bearer.token,
            expiresAt: payload.expiration.value
        )
        try await revokedToken.save(on: req.db)

        // Optionally, clear expired tokens from DB to prevent indefinite growth
        try await RevokedToken.query(on: req.db)
            .filter(\.$expiresAt < Date())
            .delete()

        return .ok
    }

    // GET /users/me
    func me(req: Request) async throws -> UserResponseDTO {
        let user = try req.auth.require(KaapiPerks.User.self)
        return try UserResponseDTO(user: user)
    }
}
