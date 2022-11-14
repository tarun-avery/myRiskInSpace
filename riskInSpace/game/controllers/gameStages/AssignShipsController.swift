
import Foundation

class AssignShipsController : GameStageControllerProtocol{

    var gameController: GameController
    var gameState: GameState
    var notificationCenter: NotificationCenter
    
    init(gameController: GameController,  gameState: inout GameState, notificationCenter: NotificationCenter) {
        self.gameController = gameController
        self.gameState = gameState
        self.notificationCenter = notificationCenter
    }
    
    func gameStageChanged(){
        
        switch gameState.gameStage {
        case .playerAssigningShips:
            print("Game stage changed to \(gameState.gameStage) AssignShipsController is observing events")
            notificationCenter.addObserver(self, selector: #selector(planetTapped), name: .planetTapped, object: nil)

            notificationCenter.post(name: .playerChoosingWhereToAssignShip, object: nil)
        default:
            print("Game stage changed to \(gameState.gameStage) AssignShipsController is not observing events")
            notificationCenter.removeObserver(self, name: .planetTapped, object: nil)
            break
        }
    }
    
    @objc func planetTapped(_ notification: Notification){
        
        let planetIndex = notification.userInfo!["tappedPlanetIndex"] as! Int
        
        if (gameState.currentPlayerOccupiesPlanet(planetIndex: planetIndex)) {
            
            gameState.planets[planetIndex].numberOfShips = gameState.planets[planetIndex].numberOfShips + 1
            gameState.players[gameState.currentPlayer].unassignedShipCount =
            gameState.players[gameState.currentPlayer].unassignedShipCount - 1
            
            notificationCenter.post(name: .shipAssignedToPlanet,object: nil)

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
                notificationCenter.post(name: .playerChoosingWhereToAssignShip, object: nil)
            }else {
                gameState.currentPlayer = 0
                
                gameController.changeGameState(newStage: .playerChooseAction)
            }
        } 
    }
}
