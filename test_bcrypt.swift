import Vapor

func test() {
    let _ = try? Bcrypt.hash("password")
}
