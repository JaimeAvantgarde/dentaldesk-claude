import Foundation

public enum APIError: Error, Equatable, LocalizedError {
    case invalidURL
    case transport(String)
    case decoding(String)
    case server(statusCode: Int, message: String)

    public var errorDescription: String? {
        switch self {
        case .invalidURL: return "URL inválida."
        case .transport(let m): return "Error de red: \(m)"
        case .decoding(let m): return "Error decodificando respuesta: \(m)"
        case .server(let code, let m): return "Error del servidor (\(code)): \(m)"
        }
    }
}
