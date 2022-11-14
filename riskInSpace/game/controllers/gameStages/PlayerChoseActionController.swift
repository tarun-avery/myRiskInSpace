//
//  PlayerChoseActionController.swift
//  riskInSpace
//
//  Created by Tarun Avery on 08/11/2022.
//

import Foundation


class PlayerChoseActionController : GameStageControllerProtocol{
    
    var gameController: GameController
    var gameState: GameState
    var notificationCenter: NotificationCenter
    
    init(gameController: GameController,  gameState: inout GameState, notificationCenter: NotificationCenter) {
        self.gameController = gameController
        self.gameState = gameState
        self.notificationCenter = notificationCenter
    }
    
    @objc func gameStageChanged(){
        
        switch gameState.gameStage {
        case .playerChooseAction:
            print("Game stage changed to \(gameState.gameStage) PlayerChoseActionController is observing events")
            notificationCenter.addObserver(self, selector: #selector(playerActionAttackTapped), name: .playerActionAttackTapped, object: nil)
            notificationCenter.addObserver(self, selector: #selector(playerActionMoveTapped), name: .playerActionMoveTapped, object: nil)
            notificationCenter.addObserver(self, selector: #selector(playerActionEndTurnTapped), name: .playerActionEndTurnTapped, object: nil)

            notificationCenter.post(name: .playersTurnStarted, object: nil)
        default:
            print("Game stage changed to \(gameState.gameStage) PlayerChoseActionController is not observing events")
            notificationCenter.removeObserver(self, name: .playerActionAttackTapped, object: nil)
            notificationCenter.removeObserver(self, name: .playerActionMoveTapped, object: nil)
            notificationCenter.removeObserver(self, name: .playerActionEndTurnTapped, object: nil)
            break
        }
    }

    @objc func playerActionAttackTapped(_ notification: Notification){
        gameController.changeGameState(newStage: .playerStartedBattle)
    }

    @objc func playerActionMoveTapped(_ notification: Notification){
        gameController.changeGameState(newStage: .playerMoving)

    }

    @objc func playerActionEndTurnTapped(_ notification: Notification){
        gameState.selectNextPlayer()

        notificationCenter.post(name: .playersTurnStarted, object: nil)
    }
}
