import Vapor

struct SignupDTO: Content, Validatable {
    var name: String
    var email: String
    var password: String
    
    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty)
        validations.add("email", as: String.self, is: .email)
        validations.add("password", as: String.self, is: .count(6...))
    }
}

struct LoginDTO: Content {
    var email: String
    var password: String
}

struct TokenResponseDTO: Content {
    var token: String
}

struct UserResponseDTO: Content {
    var id: UUID
    var name: String
    var email: String
    
    init(user: User) throws {
        self.id = try user.requireID()
        self.name = user.name
        self.email = user.email
    }
}
