
import Foundation

class GameController {
    var gameState: GameState
    var notificationCenter: NotificationCenter
    
    var planetAttackedToIndex: Int?
    var planetAttackedFromIndex: Int?
    
    init(gameState: inout GameState, notificationCenter: NotificationCenter) {
        self.gameState = gameState
        self.notificationCenter = notificationCenter
    }

    func gameLoaded() {
        gameState.gameStage = .playerAssigningShips
        gameState.currentPlayer = 0
        NotificationCenter.default.post(name: .startNextPlanetAssign, object: nil)
    }

    func currentPlayerAttack() {
        planetAttackedFromIndex = nil
        planetAttackedToIndex = nil
    }
    
    func planetToBeAttackingFromSelected(_ notification: Notification){
        planetAttackedFromIndex = (notification.userInfo!["planetAttackFromIndex"] as! Int)
    }
    
    //todo when a player has selected a planet change the game state
    func planetAssigningShipSelected(_ notification: Notification) {
        let planetAssigningShipIndex = (notification.userInfo!["planetAssigningShipIndex"] as! Int)
        gameState.planets[planetAssigningShipIndex].numberOfShips = gameState.planets[planetAssigningShipIndex].numberOfShips + 1
        gameState.players[gameState.currentPlayer].unassignedShipCount =
        gameState.players[gameState.currentPlayer].unassignedShipCount - 1
        
        
        NotificationCenter.default.post(name: .planetAssigningShipAssigned,
                                        object: nil)
        var unAssignedShips = false
        for player in gameState.players {
            if player.unassignedShipCount > 0 {
                unAssignedShips = true
                break
            }
        }
        
        if unAssignedShips == true {
            gameState.currentPlayer = gameState.currentPlayer + 1
            if(gameState.currentPlayer >= gameState.players.count) {
                gameState.currentPlayer = 0
            }
            NotificationCenter.default.post(name: .startNextPlanetAssign, object: nil)
        }else {
            gameState.currentPlayer = 0
            gameState.gameStage = .playerChooseAction
            NotificationCenter.default.post(name: .startPlayersTurn, object: nil)
        }
    }

    func planetGettingAttackedSelected(_ notification: Notification){
        planetAttackedToIndex = (notification.userInfo!["planetAttackedToIndex"] as! Int)
        executeFight()
    }
    
    
    func executeFight() {
        let planetAttackFrom = gameState.planets[planetAttackedFromIndex!]
        
        gameState.planets[planetAttackedFromIndex!].numberOfShips = planetAttackFrom.numberOfShips - 1
        gameState.planets[planetAttackedToIndex!].ownerPlayer = gameState.currentPlayer
        gameState.planets[planetAttackedToIndex!].numberOfShips = 1
        
        if(gameComplete()) {
            notificationCenter.post(name: .gameComplete, object: nil)
        } else {
            notificationCenter.post(name: .fightCompleted, object: nil)
        }
    }


    func gameComplete() -> Bool {
        var playersWithPlanets = Set<Int>()
        for planet in gameState.planets {
            playersWithPlanets.insert(planet.ownerPlayer)
            
        }
        return playersWithPlanets.count == 1
        
    }
    
}
