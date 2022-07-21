
import Foundation

class FightController {
    var gameState: GameState
    var notificationCenter: NotificationCenter
    
    var planetAttackedToIndex: Int?
    var planetAttackedFromIndex: Int?
    
    init(gameState: inout GameState, notificationCenter: NotificationCenter) {
        self.gameState = gameState
        self.notificationCenter = notificationCenter
    }
    
    func currentPlayerAttack() {
        planetAttackedFromIndex = nil
        planetAttackedToIndex = nil
    }
    
    
    func planetToBeAttackingFromSelected(_ notification: Notification){
        planetAttackedFromIndex = (notification.userInfo!["planetAttackFromIndex"] as! Int)
        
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
