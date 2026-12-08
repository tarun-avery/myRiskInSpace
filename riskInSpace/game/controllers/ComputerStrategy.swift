enum ComputerStrategy {
  static func completeSetup(game: inout GameState) {
    while playSetupStep(game: &game) {}
  }

  @discardableResult
  static func playSetupStep(game: inout GameState) -> Bool {
    switch game.stage {
    case .claiming:
      let available = game.territories.indices.filter { game.maxPlacement(at: $0) > 0 }
      let choice = available.max { claimScore($0, game) < claimScore($1, game) }
      return choice.map { game.placeShips(at: $0) } ?? false
    case .setupDeploy:
      guard let sector = deploymentSector(in: game) else { return false }
      return game.placeShips(at: sector, count: game.setupQuota)
    case .setupNeutral:
      let opponent = 1 - game.currentPlayer
      let choices = game.territories.indices.filter { game.maxPlacement(at: $0) > 0 }
      let choice = choices.max {
        neighbours(of: opponent, from: $0, in: game) < neighbours(of: opponent, from: $1, in: game)
      }
      return choice.map { game.placeShips(at: $0) } ?? false
    default:
      return false
    }
  }

  @discardableResult
  static func playTurnStep(game: inout GameState) -> Bool {
    switch game.stage {
    case .reinforcing, .forcedTrade, .bonusDeploy:
      if let cards = game.suggestedTrade() {
        return game.trade(cards, bonusSector: game.ownedBonusSectors(for: cards).first)
      }
      guard let sector = deploymentSector(in: game) else { return false }
      return game.placeShips(at: sector, count: game.reinforcements)
    case .attacking:
      guard let attack = bestAttack(in: game) else { return game.finishAttacks() }
      return game.declareAttack(from: attack.from, to: attack.to, dice: attack.dice)
    case .defending:
      return game.defend(dice: game.maxDefenceDice)
    case .occupying:
      guard let attack = game.pendingAttack, let range = game.occupationRange else { return false }
      let forward = hasEnemyNeighbour(attack.to, in: game)
      return game.finishOccupation(total: forward ? range.upperBound : range.lowerBound)
    case .fortifying:
      if let move = fortification(in: game) {
        return game.fortify(
          from: move.from, to: move.to, count: game.territories[move.from].ships - 1)
      }
      return game.finishTurn()
    default:
      return false
    }
  }

  private static func deploymentSector(in game: GameState) -> Int? {
    game.territories.indices.filter { game.maxPlacement(at: $0) > 0 }.max {
      deploymentScore($0, in: game) < deploymentScore($1, in: game)
    }
  }

  private static func deploymentScore(_ sector: Int, in game: GameState) -> Int {
    guard hasEnemyNeighbour(sector, in: game) else { return 0 }
    let weakestNeighbour =
      SpaceMap.neighbours[sector]
      .filter { game.territories[$0].owner != game.currentPlayer }
      .map { game.territories[$0].ships }.min() ?? 1
    let ships = min(12, game.territories[sector].ships)
    return 20 + ships - min(12, weakestNeighbour) + claimScore(sector, game)
  }

  private static func bestAttack(in game: GameState) -> Attack? {
    var best: Attack?
    var bestScore = Int.min
    for source in game.territories.indices {
      let available = game.territories[source].ships - 1
      for target in game.attackTargets(from: source) {
        let defence = game.territories[target].ships
        guard available >= max(3, defence + 1) else { continue }
        let score =
          min(20, available - defence) + claimScore(target, game)
          + (game.territories[target].owner == GameState.neutral ? 0 : 2)
        if score > bestScore {
          bestScore = score
          best = Attack(from: source, to: target, dice: game.maxAttackDice(from: source))
        }
      }
    }
    return best
  }

  private static func fortification(in game: GameState) -> (from: Int, to: Int)? {
    // Walk back from the front so a fleet can move towards it one lane per turn.
    var distance: [Int: Int] = [:]
    var frontier = game.territories.indices.filter {
      game.territories[$0].owner == game.currentPlayer && hasEnemyNeighbour($0, in: game)
    }
    for sector in frontier { distance[sector] = 0 }
    var index = 0
    while index < frontier.count {
      let sector = frontier[index]
      index += 1
      for neighbour in SpaceMap.neighbours[sector]
      where game.territories[neighbour].owner == game.currentPlayer && distance[neighbour] == nil {
        distance[neighbour] = distance[sector, default: 0] + 1
        frontier.append(neighbour)
      }
    }

    let sources = frontier.sorted { game.territories[$0].ships > game.territories[$1].ships }
    for source in sources {
      guard let depth = distance[source], depth > 0 else { continue }
      if let target = game.fortifyTargets(from: source).first(where: { distance[$0] == depth - 1 })
      {
        return (source, target)
      }
    }
    return nil
  }

  private static func claimScore(_ sector: Int, _ game: GameState) -> Int {
    let system = SpaceMap.sectors[sector].system
    return SpaceMap.sectors.count {
      $0.system == system && game.territories[$0.id].owner == game.currentPlayer
    }
  }

  private static func neighbours(of owner: Int, from sector: Int, in game: GameState) -> Int {
    SpaceMap.neighbours[sector].count { game.territories[$0].owner == owner }
  }

  private static func hasEnemyNeighbour(_ sector: Int, in game: GameState) -> Bool {
    SpaceMap.neighbours[sector].contains { game.territories[$0].owner != game.currentPlayer }
  }
}
