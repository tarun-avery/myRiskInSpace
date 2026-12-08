enum GameStage: String, Codable {
  case claiming
  case setupDeploy
  case setupNeutral
  case reinforcing
  case attacking
  case defending
  case occupying
  case forcedTrade
  case bonusDeploy
  case fortifying
  case finished
}

struct Attack: Codable, Equatable {
  let from: Int
  let to: Int
  let dice: Int
}

struct BattleResult: Codable, Equatable {
  let attack: Attack
  let attackRolls: [Int]
  let defenceRolls: [Int]
  let attackerLosses: Int
  let defenderLosses: Int
  let captured: Bool
}
