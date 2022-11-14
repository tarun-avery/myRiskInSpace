//
//  PlayerChoseActionController.swift
//  riskInSpace
//
//  Created by Tarun Avery on 08/11/2022.
//

import Foundation


class PlayerAttackingController : GameStageControllerProtocol{
    
    var gameController: GameController
    var gameState: GameState
    var notificationCenter: NotificationCenter
    
    var battleStage: BattleStage = .choosingPlanetToAttack
    var planetAttackedFromIndex: Int?
    var planetAttackedToIndex: Int?
    
    init(gameController: GameController,  gameState: inout GameState, notificationCenter: NotificationCenter) {
        self.gameController = gameController
        self.gameState = gameState
        self.notificationCenter = notificationCenter
    }
    
    fileprivate func setInitialAttackState() {
        battleStage = .choosingPlanetToAttackFrom
        planetAttackedToIndex = nil
        planetAttackedFromIndex = nil
    }
    
    func gameStageChanged(){
        
        switch gameState.gameStage {
        case .playerStartedBattle:
            print("Game stage changed to \(gameState.gameStage) PlayerAttackingController is observing events")
            notificationCenter.addObserver(self, selector: #selector(planetTapped), name: .planetTapped, object: nil)
            
            setInitialAttackState()
            
            notificationCenter.post(name: .playerChoosingWhereToAttackFrom, object: nil)
        default:
            print("Game stage changed to \(gameState.gameStage) PlayerAttackingController is not observing events")
            notificationCenter.removeObserver(self, name: .planetTapped, object: nil)
            break
        }
    }
    
    @objc func planetTapped(_ notification: Notification){
        let planetIndex = notification.userInfo!["tappedPlanetIndex"] as! Int
        
        switch battleStage{
        case .choosingPlanetToAttackFrom:
            if (gameState.currentPlayer == gameState.planets[planetIndex].ownerPlayer) {
                planetAttackedFromIndex = planetIndex
                battleStage = .choosingPlanetToAttack
                
                notificationCenter.post(name: .playerChoosingWhereToAttack, object: nil)
            }
        case .choosingPlanetToAttack:
            if (gameState.currentPlayer != gameState.planets[planetIndex].ownerPlayer) {
                planetAttackedToIndex = planetIndex
                battleStage = .battleStarted
                
                notificationCenter.post(name: .battleStarted, object: nil,
                                                userInfo: ["planetAttackedFromIndex": planetAttackedFromIndex!,
                                                           "planetAttackedToIndex": planetAttackedToIndex!])
                executeFight()
            }
        case .battleStarted:
            break
        case .battleComplete:
            break
        }
    }
    
    
    func executeFight() {
        let planetAttackFrom = gameState.planets[planetAttackedFromIndex!]
        
        gameState.planets[planetAttackedFromIndex!].numberOfShips = planetAttackFrom.numberOfShips - 1
        gameState.planets[planetAttackedToIndex!].ownerPlayer = gameState.currentPlayer
        gameState.planets[planetAttackedToIndex!].numberOfShips = 1
        
        if(gameComplete()) {
            notificationCenter.post(name: .gameCompleted, object: nil)
        } else {
            gameController.changeGameState(newStage: .playerChooseAction)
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

enum BattleStage {
    case choosingPlanetToAttackFrom
    case choosingPlanetToAttack
    case battleStarted
    case battleComplete
}
