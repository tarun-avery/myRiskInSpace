import Foundation

enum GameStore {
  private static var key: String {
    #if DEBUG
      let arguments = ProcessInfo.processInfo.arguments
      if let index = arguments.firstIndex(of: "-testSaveSlot"),
        arguments.indices.contains(index + 1)
      {
        return "riskInSpace.match.test.\(arguments[index + 1])"
      }
    #endif
    return "riskInSpace.match.v1"
  }

  static func load() -> GameState? {
    guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
    return try? JSONDecoder().decode(GameState.self, from: data)
  }

  static func save(_ game: GameState) {
    guard let data = try? JSONEncoder().encode(game) else { return }
    UserDefaults.standard.set(data, forKey: key)
  }
}
