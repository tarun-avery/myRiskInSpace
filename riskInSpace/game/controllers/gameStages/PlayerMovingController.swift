//
//  PlayerMovingController.swift
//  riskInSpace
//
//  Created by Tarun Avery on 10/11/2022.
//

import Foundation


class PlayerMovingController : GameStageControllerProtocol{
    
    var gameController: GameController
    var gameState: GameState
    var notificationCenter: NotificationCenter
    
    var moveStage: MoveStage = .choosingPlanetToMoveFrom
    var planetMovingFromIndex: Int?
    var planetMovingToIndex: Int?
    
    init(gameController: GameController,  gameState: inout GameState, notificationCenter: NotificationCenter) {
        self.gameController = gameController
        self.gameState = gameState
        self.notificationCenter = notificationCenter
    }
    
    fileprivate func setInitialMoveState() {
        moveStage = .choosingPlanetToMoveFrom
        planetMovingFromIndex = nil
        planetMovingToIndex = nil
    }
    
    func gameStageChanged(){
        
        switch gameState.gameStage {
        case .playerMoving:
            print("Game stage changed to \(gameState.gameStage) PlayerMovingController is observing events")
            notificationCenter.addObserver(self, selector: #selector(planetTapped), name: .planetTapped, object: nil)
            
            setInitialMoveState()
            
            notificationCenter.post(name: .playerChoosingWhereToMoveFrom, object: nil)
        default:
            print("Game stage changed to \(gameState.gameStage) PlayerMovingController is not observing events")
            notificationCenter.removeObserver(self, name: .planetTapped, object: nil)
            break
        }
    }
    
    @objc func planetTapped(_ notification: Notification){
        let planetIndex = notification.userInfo!["tappedPlanetIndex"] as! Int
        
        switch moveStage{
        case .choosingPlanetToMoveFrom:
            if (gameState.currentPlayer == gameState.planets[planetIndex].ownerPlayer) {
                planetMovingFromIndex = planetIndex
                moveStage = .choosingPlanetToMoveTo
                
                notificationCenter.post(name: .playerChoosingWhereToMoveTo, object: nil)
            }
        case .choosingPlanetToMoveTo:
            if (gameState.currentPlayer == gameState.planets[planetIndex].ownerPlayer) {
                planetMovingToIndex = planetIndex
                moveStage = .moveDone
                executeMove()

                notificationCenter.post(name: .moveDone, object: nil,
                                                userInfo: nil)
                
                gameController.changeGameState(newStage: .playerChooseAction)
            }
        case .moveDone:
            break
        }
    }
    
    
    func executeMove() {
        gameState.planets[planetMovingFromIndex!].numberOfShips =  gameState.planets[planetMovingFromIndex!].numberOfShips-1
        gameState.planets[planetMovingToIndex!].numberOfShips += 1 //'+= 1' is shortcut for above or '-= 1'
        print("execute move")
    }

}

enum MoveStage {
    case choosingPlanetToMoveFrom
    case choosingPlanetToMoveTo
    case moveDone
}
