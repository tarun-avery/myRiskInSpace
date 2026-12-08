import XCTest

@testable import riskInSpace

final class RiskRulesTests: XCTestCase {
  func testMapHasSixConnectedSystemsAndBalancedCardDeck() {
    XCTAssertEqual(SpaceMap.sectors.count, 42)
    XCTAssertEqual(SpaceMap.systems.map(\.bonus).sorted(), [2, 2, 3, 5, 5, 7])
    var visited: Set<Int> = [0]
    var frontier = [0]
    while let sector = frontier.popLast() {
      for neighbour in SpaceMap.neighbours[sector] where visited.insert(neighbour).inserted {
        frontier.append(neighbour)
      }
    }
    XCTAssertEqual(visited.count, 42)
    XCTAssertEqual(GameState.deck.count, 44)
  }

  func testTwoPlayerSetupDealsEqualSectorsAndAlternatesNeutralPlacement() {
    var game = GameState(playerCount: 2, solo: true, firstPlayer: 0)
    for owner in [0, 1, GameState.neutral] {
      XCTAssertEqual(game.territoryCount(for: owner), 14)
    }
    let owned = game.territories.firstIndex { $0.owner == 0 }!
    let neutral = game.territories.firstIndex { $0.owner == GameState.neutral }!
    XCTAssertFalse(game.placeShips(at: neutral))
    XCTAssertTrue(game.placeShips(at: owned, count: 2))
    XCTAssertEqual(game.stage, .setupNeutral)
    XCTAssertTrue(game.placeShips(at: neutral))
    XCTAssertEqual(game.currentPlayer, 1)
  }

  func testDraftAndDeploymentCompleteBeforeFirstReinforcement() {
    var game = GameState(playerCount: 5, firstPlayer: 3)
    XCTAssertEqual(game.stage, .claiming)
    while game.stage == .claiming {
      XCTAssertTrue(game.placeShips(at: game.territories.firstIndex { $0.owner == nil }!))
    }
    while game.stage == .setupDeploy {
      XCTAssertTrue(
        game.placeShips(at: game.territories.firstIndex { $0.owner == game.currentPlayer }!))
    }
    XCTAssertEqual(game.currentPlayer, 3)
    XCTAssertEqual(game.stage, .reinforcing)
    for player in game.players.indices {
      XCTAssertEqual(game.territories.filter { $0.owner == player }.reduce(0) { $0 + $1.ships }, 25)
    }
  }

  func testCombatTiesDefendAndCaptureRequiresTheFinalDiceCount() {
    var game = battleFixture()
    XCTAssertFalse(game.declareAttack(from: 0, to: 41, dice: 3))
    XCTAssertFalse(game.declareAttack(from: 0, to: 1, dice: 4))
    XCTAssertTrue(game.declareAttack(from: 0, to: 1, dice: 3))
    XCTAssertTrue(game.defend(dice: 1, roll: { 4 }))
    XCTAssertEqual(game.lastBattle?.attackerLosses, 1)
    XCTAssertEqual(game.territories[1].owner, 1)
    XCTAssertTrue(game.declareAttack(from: 0, to: 1, dice: 3))
    var rolls = [4, 3, 6, 1].makeIterator()
    XCTAssertTrue(game.defend(dice: 1, roll: { rolls.next()! }))
    XCTAssertEqual(game.lastBattle?.attackRolls, [6, 4, 3])
    XCTAssertEqual(game.stage, .occupying)
    XCTAssertFalse(game.finishOccupation(total: 2))
    XCTAssertTrue(game.finishOccupation(total: 4))
    XCTAssertEqual(game.territories[1].ships, 4)
    XCTAssertEqual(game.territories[0].ships, 1)
    XCTAssertEqual(game.stage, .attacking)
  }

  func testFortifyingEndsTurnAndOnlyAdjacentFriendlySectorsAreLegal() {
    var game = battleFixture()
    game.territories[1].owner = 0
    game.territories[41].owner = 0
    XCTAssertTrue(game.finishAttacks())
    XCTAssertFalse(game.fortify(from: 0, to: 41, count: 1))
    XCTAssertFalse(game.fortify(from: 0, to: 1, count: 6))
    XCTAssertTrue(game.fortify(from: 0, to: 1, count: 5))
    XCTAssertEqual(game.currentPlayer, 1)
    XCTAssertEqual(game.stage, .reinforcing)
    XCTAssertFalse(game.fortify(from: 0, to: 1, count: 1))
  }

  func testEliminationTransfersCardsAndForcesMidTurnTrade() {
    var game = battleFixture(playerCount: 3)
    game.players[0].hand = [0, 3, 6]
    game.players[1].hand = [1, 4, 7]
    game.drawPile.removeAll { (0...7).contains($0) && $0 != 2 && $0 != 5 }
    capture(1, in: &game)
    XCTAssertEqual(game.stage, .forcedTrade)
    XCTAssertEqual(game.players[0].hand.count, 6)
    XCTAssertTrue(game.players[1].hand.isEmpty)
    XCTAssertTrue(game.trade([0, 3, 6], bonusSector: 0))
    XCTAssertEqual(game.territories[0].ships, 5)
    XCTAssertEqual(game.reinforcements, 4)
    XCTAssertEqual(game.stage, .bonusDeploy)
    XCTAssertTrue(game.placeShips(at: 0, count: 4))
    XCTAssertEqual(game.stage, .attacking)
    XCTAssertTrue(game.finishAttacks())
    XCTAssertEqual(game.players[0].hand.count, 4)
    XCTAssertTrue(game.finishTurn())
    XCTAssertEqual(game.currentPlayer, 2)
  }

  func testConquestDrawsOnlyOneCardAndTwoPlayerVictoryIgnoresNeutralSectors() {
    var game = battleFixture()
    game.territories[2].owner = GameState.neutral
    game.territories[3].owner = GameState.neutral
    capture(2, in: &game, from: 4)
    capture(3, in: &game, from: 0)
    XCTAssertTrue(game.finishAttacks())
    XCTAssertEqual(game.players[0].hand.count, 1)

    game = battleFixture()
    game.territories[2].owner = GameState.neutral
    game.territories[8].owner = GameState.neutral
    capture(1, in: &game)
    XCTAssertEqual(game.winner, 0)
    XCTAssertEqual(game.stage, .finished)
    XCTAssertGreaterThan(game.territoryCount(for: GameState.neutral), 0)
    XCTAssertFalse(game.finishTurn())
  }

  func testPendingDefenceRoundTripsAndCannotBeResolvedTwice() throws {
    var game = battleFixture()
    XCTAssertTrue(game.declareAttack(from: 0, to: 1, dice: 3))
    var restored = try JSONDecoder().decode(GameState.self, from: JSONEncoder().encode(game))
    XCTAssertEqual(restored, game)
    XCTAssertTrue(restored.defend(dice: 1, roll: { 4 }))
    XCTAssertFalse(restored.defend(dice: 1, roll: { 4 }))
  }

  func testStartingHandMustBeTradedAndControlledSystemsAddIncome() {
    var game = battleFixture(playerCount: 3)
    for sector in SpaceMap.sectors where sector.system == 0 {
      game.territories[sector.id].owner = 0
    }
    game.currentPlayer = 2
    game.stage = .fortifying
    game.players[0].hand = [0, 1, 2, 3, 4]
    XCTAssertTrue(game.finishTurn())
    XCTAssertEqual(game.controlledSystems(for: 0), [0])
    XCTAssertEqual(game.reinforcements, 3 + SpaceMap.systems[0].bonus)
    XCTAssertTrue(game.mustTrade)
    XCTAssertFalse(game.placeShips(at: 0))
    XCTAssertFalse(game.trade([0, 1, 2], bonusSector: 10))
    XCTAssertTrue(game.trade([0, 1, 2], bonusSector: 2))
    XCTAssertEqual(game.territories[2].ships, 3)
    XCTAssertEqual(game.reinforcements, 7 + SpaceMap.systems[0].bonus)
    XCTAssertTrue(game.placeShips(at: 2))
    XCTAssertFalse(game.canTrade)
  }

  func testCardSetsHaveThreeDistinctCardsAndAtMostOneWild() {
    XCTAssertTrue(GameState.isCardSet([0, 3, 6]))
    XCTAssertTrue(GameState.isCardSet([0, 1, 2]))
    XCTAssertTrue(GameState.isCardSet([0, 3, 42]))
    XCTAssertFalse(GameState.isCardSet([0, 0, 42]))
    XCTAssertFalse(GameState.isCardSet([0, 42, 43]))
    XCTAssertFalse(GameState.isCardSet([0, 1, 3]))
  }

  func testQuickSetupCanCompleteEveryPlayerCount() {
    for count in 2...6 {
      var game = GameState(playerCount: count, firstPlayer: 0)
      ComputerStrategy.completeSetup(game: &game)
      XCTAssertEqual(game.stage, .reinforcing)
      XCTAssertEqual(game.currentPlayer, 0)
      XCTAssertTrue(game.setupReserves.allSatisfy { $0 == 0 })
      XCTAssertTrue(game.territories.allSatisfy { $0.owner != nil && $0.ships > 0 })
      if count == 2 {
        let neutralShips = game.territories.filter { $0.owner == GameState.neutral }.reduce(0) {
          $0 + $1.ships
        }
        XCTAssertEqual(neutralShips, 40)
      }
    }
  }

  private func battleFixture(playerCount: Int = 2) -> GameState {
    var game = GameState(playerCount: playerCount, firstPlayer: 0)
    let other = playerCount == 2 ? GameState.neutral : 2
    game.territories = Array(repeating: Territory(owner: other, ships: 1), count: 42)
    game.territories[0] = Territory(owner: 0, ships: 6)
    game.territories[1] = Territory(owner: 1, ships: 1)
    game.territories[4] = Territory(owner: 0, ships: 4)
    if playerCount == 2 { game.territories[8].owner = 1 }
    game.stage = .attacking
    return game
  }

  private func capture(_ target: Int, in game: inout GameState, from source: Int = 0) {
    XCTAssertTrue(game.declareAttack(from: source, to: target, dice: 3))
    var rolls = [6, 6, 6, 1].makeIterator()
    XCTAssertTrue(game.defend(dice: 1, roll: { rolls.next()! }))
    XCTAssertTrue(game.finishOccupation(total: 3))
  }
}
