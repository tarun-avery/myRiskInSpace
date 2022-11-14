
import Foundation

class GameController {
    var gameState: GameState
    var notificationCenter: NotificationCenter

    var gateStageControllers: [GameStageControllerProtocol] = []

    
    init(gameState: inout GameState, notificationCenter: NotificationCenter) {
        self.gameState = gameState
        self.notificationCenter = notificationCenter

        gateStageControllers.append(AssignShipsController(gameController: self, gameState: &gameState, notificationCenter: notificationCenter))
        gateStageControllers.append(PlayerChoseActionController(gameController: self, gameState: &gameState, notificationCenter: notificationCenter))
        gateStageControllers.append(PlayerAttackingController(gameController: self, gameState: &gameState, notificationCenter: notificationCenter))
        gateStageControllers.append(PlayerMovingController(gameController: self, gameState: &gameState, notificationCenter: notificationCenter))
    }

    func changeGameState(newStage: GameStage) {
        gameState.gameStage = newStage

        for gameStateController in gateStageControllers {
            gameStateController.gameStageChanged()
        }
    }

    
    @objc func gameLoaded() {
        gameState.currentPlayer = 0

        changeGameState(newStage: .playerAssigningShips)
    }
}
