import Foundation

struct Player: Codable, Equatable {
  let name: String
  var hand: [Int] = []
}

struct Territory: Codable, Equatable {
  var owner: Int?
  var ships: Int = 0
}

enum ShipClass: String, CaseIterable {
  case fighter = "Fighter"
  case cruiser = "Cruiser"
  case dreadnought = "Dreadnought"
  case wild = "Wild"

  static func cardClass(_ card: Int) -> ShipClass {
    card < SpaceMap.sectors.count ? allCases[card % 3] : .wild
  }
}

struct GameState: Codable, Equatable {
  static let neutral = -1
  static let deck = Array(0..<(SpaceMap.sectors.count + 2))
  private static let tradeValues = [4, 6, 8, 10, 12, 15]

  let solo: Bool
  let firstPlayer: Int
  var players: [Player]
  var territories: [Territory]
  var currentPlayer: Int
  var stage: GameStage
  var drawPile = Self.deck.shuffled()
  private(set) var discardPile: [Int] = []
  private(set) var trades = 0
  private(set) var turn = 0
  private(set) var reinforcements = 0
  private(set) var setupReserves: [Int]
  private(set) var setupQuota: Int
  private(set) var pendingAttack: Attack?
  private(set) var lastBattle: BattleResult?
  private(set) var winner: Int?
  private(set) var capturedThisTurn = false
  private(set) var earnedCard: Int?
  private var territoryBonusClaimed = false
  private var beganDeploying = false
  private var lastEliminated: Int?

  init(playerCount: Int, solo: Bool = false, firstPlayer: Int? = nil) {
    precondition((2...6).contains(playerCount) && (!solo || playerCount == 2))
    let firstPlayer = firstPlayer ?? Int.random(in: 0..<playerCount)
    precondition((0..<playerCount).contains(firstPlayer))
    self.solo = solo
    self.firstPlayer = firstPlayer
    players = (0..<playerCount).map { index in
      let name = solo ? (index == 0 ? "You" : "Computer") : "Player \(index + 1)"
      return Player(name: name)
    }
    currentPlayer = firstPlayer
    territories = Array(repeating: Territory(), count: SpaceMap.sectors.count)
    stage = .claiming
    setupReserves = Array(repeating: 50 - 5 * playerCount, count: playerCount)
    setupQuota = 1

    if playerCount == 2 {
      let order = territories.indices.shuffled()
      for (index, id) in order.enumerated() {
        let owner = [0, 1, Self.neutral][index % 3]
        territories[id] = Territory(owner: owner, ships: 1)
      }
      setupReserves = Array(repeating: 26, count: playerCount)
      setupQuota = 2
      stage = .setupDeploy
    }
  }

  var isComputerTurn: Bool { solo && currentPlayer == 1 }
  var isComputerDefending: Bool { solo && defendingPlayer == 1 }
  var hand: [Int] { players[currentPlayer].hand }
  var tradeValue: Int {
    trades < Self.tradeValues.count ? Self.tradeValues[trades] : 15 + 5 * (trades - 5)
  }
  var canTrade: Bool {
    stage == .forcedTrade || (stage == .reinforcing && !beganDeploying)
  }
  var mustTrade: Bool {
    stage == .forcedTrade || (stage == .reinforcing && hand.count >= 5)
  }
  var defendingPlayer: Int? {
    guard stage == .defending, let attack = pendingAttack else { return nil }
    let owner = territories[attack.to].owner
    return owner == Self.neutral ? 1 - currentPlayer : owner
  }
  var maxDefenceDice: Int {
    guard stage == .defending, let attack = pendingAttack else { return 0 }
    return min(2, territories[attack.to].ships)
  }
  var occupationRange: ClosedRange<Int>? {
    guard stage == .occupying, let attack = pendingAttack else { return nil }
    let maxShips = territories[attack.to].ships + territories[attack.from].ships - 1
    return attack.dice...maxShips
  }

  func territoryCount(for player: Int) -> Int {
    territories.count { $0.owner == player }
  }

  func name(of owner: Int?) -> String {
    guard let owner else { return "Unclaimed" }
    return owner == Self.neutral ? "Neutral" : players[owner].name
  }

  func controlledSystems(for player: Int) -> [Int] {
    SpaceMap.systems.indices.filter { system in
      SpaceMap.sectors.filter { $0.system == system }.allSatisfy {
        territories[$0.id].owner == player
      }
    }
  }

  func income(for player: Int) -> Int {
    max(3, territoryCount(for: player) / 3)
      + controlledSystems(for: player).reduce(0) { $0 + SpaceMap.systems[$1].bonus }
  }

  func maxPlacement(at sector: Int) -> Int {
    guard territories.indices.contains(sector) else { return 0 }
    let owner = territories[sector].owner
    switch stage {
    case .claiming:
      return owner == nil ? 1 : 0
    case .setupDeploy:
      return owner == currentPlayer ? setupQuota : 0
    case .setupNeutral:
      return owner == Self.neutral ? 1 : 0
    case .reinforcing, .bonusDeploy:
      return owner == currentPlayer && !mustTrade ? reinforcements : 0
    default:
      return 0
    }
  }

  @discardableResult
  mutating func placeShips(at sector: Int, count: Int = 1) -> Bool {
    guard count > 0, count <= maxPlacement(at: sector) else { return false }
    territories[sector].ships += count

    switch stage {
    case .claiming:
      territories[sector].owner = currentPlayer
      setupReserves[currentPlayer] -= 1
      advancePlayer()
      if territories.allSatisfy({ $0.owner != nil }) {
        // When the last claim is made, the next seat places the next ship.
        stage = .setupDeploy
      }
    case .setupDeploy:
      setupReserves[currentPlayer] -= count
      setupQuota -= count
      if setupQuota == 0 {
        if players.count == 2 {
          stage = .setupNeutral
        } else {
          advanceSetup()
        }
      }
    case .setupNeutral:
      advanceSetup()
    case .reinforcing, .bonusDeploy:
      beganDeploying = true
      reinforcements -= count
      if reinforcements == 0 {
        stage = .attacking
      }
    default:
      break
    }
    return true
  }

  func attackTargets(from sector: Int) -> [Int] {
    guard stage == .attacking, territories.indices.contains(sector),
      territories[sector].owner == currentPlayer, territories[sector].ships > 1
    else { return [] }
    return SpaceMap.neighbours[sector].filter { territories[$0].owner != currentPlayer }
  }

  func maxAttackDice(from sector: Int) -> Int {
    attackTargets(from: sector).isEmpty ? 0 : min(3, territories[sector].ships - 1)
  }

  @discardableResult
  mutating func declareAttack(from: Int, to: Int, dice: Int) -> Bool {
    guard attackTargets(from: from).contains(to), dice > 0, dice <= maxAttackDice(from: from)
    else { return false }
    pendingAttack = Attack(from: from, to: to, dice: dice)
    lastBattle = nil
    stage = .defending
    return true
  }

  @discardableResult
  mutating func defend(dice: Int, roll: () -> Int = { Int.random(in: 1...6) }) -> Bool {
    guard let attack = pendingAttack, dice > 0, dice <= maxDefenceDice else { return false }
    let attackRolls = (0..<attack.dice).map { _ in roll() }.sorted(by: >)
    let defenceRolls = (0..<dice).map { _ in roll() }.sorted(by: >)
    var attackLoss = 0
    var defenceLoss = 0
    for (attacking, defending) in zip(attackRolls, defenceRolls) {
      if attacking > defending {
        defenceLoss += 1
      } else {
        attackLoss += 1
      }
    }
    territories[attack.from].ships -= attackLoss
    territories[attack.to].ships -= defenceLoss
    let captured = territories[attack.to].ships == 0
    lastBattle = BattleResult(
      attack: attack, attackRolls: attackRolls, defenceRolls: defenceRolls,
      attackerLosses: attackLoss, defenderLosses: defenceLoss, captured: captured
    )

    if captured {
      let defeated = territories[attack.to].owner
      territories[attack.to] = Territory(owner: currentPlayer, ships: attack.dice)
      territories[attack.from].ships -= attack.dice
      capturedThisTurn = true
      if let defeated, defeated != Self.neutral, territoryCount(for: defeated) == 0 {
        players[currentPlayer].hand += players[defeated].hand
        players[defeated].hand.removeAll()
        lastEliminated = defeated
      }
      stage = .occupying
    } else {
      pendingAttack = nil
      stage = .attacking
    }
    return true
  }

  @discardableResult
  mutating func finishOccupation(total: Int) -> Bool {
    guard let range = occupationRange, range.contains(total), let attack = pendingAttack
    else { return false }
    let extra = total - territories[attack.to].ships
    territories[attack.from].ships -= extra
    territories[attack.to].ships = total
    pendingAttack = nil

    if players.indices.allSatisfy({ $0 == currentPlayer || territoryCount(for: $0) == 0 }) {
      winner = currentPlayer
      stage = .finished
    } else if lastEliminated != nil && hand.count >= 6 {
      stage = .forcedTrade
    } else {
      stage = .attacking
    }
    lastEliminated = nil
    return true
  }

  static func isCardSet(_ cards: [Int]) -> Bool {
    guard cards.count == 3, Set(cards).count == 3, cards.allSatisfy(deck.contains)
    else { return false }
    let classes = Set(cards.map(ShipClass.cardClass))
    if classes.contains(.wild) {
      return cards.count { ShipClass.cardClass($0) == .wild } == 1
    }
    return classes.count == 1 || classes.count == 3
  }

  func ownedBonusSectors(for cards: [Int]) -> [Int] {
    guard !territoryBonusClaimed else { return [] }
    return cards.filter {
      territories.indices.contains($0) && territories[$0].owner == currentPlayer
    }
  }

  func suggestedTrade() -> [Int]? {
    guard canTrade, hand.count >= 3 else { return nil }
    var firstSet: [Int]?
    for a in 0..<(hand.count - 2) {
      for b in (a + 1)..<(hand.count - 1) {
        for c in (b + 1)..<hand.count {
          let set = [hand[a], hand[b], hand[c]]
          guard Self.isCardSet(set) else { continue }
          if !ownedBonusSectors(for: set).isEmpty { return set }
          if firstSet == nil { firstSet = set }
        }
      }
    }
    return firstSet
  }

  @discardableResult
  mutating func trade(_ cards: [Int], bonusSector: Int?) -> Bool {
    guard canTrade, Self.isCardSet(cards), cards.allSatisfy(hand.contains) else { return false }
    let bonuses = ownedBonusSectors(for: cards)
    if let bonusSector {
      guard bonuses.contains(bonusSector) else { return false }
      territories[bonusSector].ships += 2
      territoryBonusClaimed = true
    } else if !bonuses.isEmpty {
      return false
    }

    players[currentPlayer].hand.removeAll { cards.contains($0) }
    discardPile.append(contentsOf: cards)
    reinforcements += tradeValue
    trades += 1
    if stage == .forcedTrade && hand.count <= 4 {
      stage = .bonusDeploy
    }
    return true
  }

  @discardableResult
  mutating func finishAttacks() -> Bool {
    guard stage == .attacking else { return false }
    if capturedThisTurn {
      if drawPile.isEmpty {
        drawPile = discardPile.shuffled()
        discardPile.removeAll()
      }
      earnedCard = drawPile.popLast()
      if let earnedCard {
        players[currentPlayer].hand.append(earnedCard)
      }
    }
    stage = .fortifying
    return true
  }

  func fortifyTargets(from sector: Int) -> [Int] {
    guard stage == .fortifying, territories.indices.contains(sector),
      territories[sector].owner == currentPlayer, territories[sector].ships > 1
    else { return [] }
    return SpaceMap.neighbours[sector].filter { territories[$0].owner == currentPlayer }
  }

  @discardableResult
  mutating func fortify(from: Int, to: Int, count: Int) -> Bool {
    guard fortifyTargets(from: from).contains(to), count > 0, count < territories[from].ships
    else { return false }
    territories[from].ships -= count
    territories[to].ships += count
    return finishTurn()
  }

  @discardableResult
  mutating func finishTurn() -> Bool {
    guard stage == .fortifying else { return false }
    repeat {
      advancePlayer()
    } while territoryCount(for: currentPlayer) == 0
    beginTurn()
    return true
  }

  private mutating func advancePlayer() {
    currentPlayer = (currentPlayer + 1) % players.count
  }

  private mutating func advanceSetup() {
    if setupReserves.allSatisfy({ $0 == 0 }) {
      currentPlayer = firstPlayer
      beginTurn()
      return
    }
    repeat {
      advancePlayer()
    } while setupReserves[currentPlayer] == 0
    setupQuota = players.count == 2 ? 2 : 1
    stage = .setupDeploy
  }

  private mutating func beginTurn() {
    turn += 1
    reinforcements = income(for: currentPlayer)
    stage = .reinforcing
    capturedThisTurn = false
    earnedCard = nil
    territoryBonusClaimed = false
    beganDeploying = false
    lastBattle = nil
  }
}
