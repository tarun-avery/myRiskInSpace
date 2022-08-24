//
//  PlayLMGameViewController.swift
//  riskInSpace
//
//  Created by Tarun Avery on 20/07/2022.
//

import UIKit

class ParentViewController: UIViewController {
    

    var gameState = GameState()
    

    private lazy var localMultiplayerVC = PlanetsViewController(gameState: &gameState)
    private lazy var gameInteractionVC = GameInteractionViewController(gameState: &gameState)
    private lazy var fightController = GameController(gameState: &gameState, notificationCenter: NotificationCenter.default)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addChildVCs()
        
        NotificationCenter.default.addObserver(self, selector: #selector(currentPlayerAttack), name: .currentPlayerAttack, object: nil)
     
        NotificationCenter.default.addObserver(self, selector: #selector(planetToBeAttackingFromSelected), name: .planetToBeAttackingFromSelected, object: nil)
        
        // todo handle player army assigned
        NotificationCenter.default.addObserver(self, selector: #selector(planetAssigningShipSelected), name: .planetAssigningShipSelected, object: nil)
 
        NotificationCenter.default.addObserver(self, selector: #selector(planetGettingAttackedSelected), name: .planetGettingAttackedSelected, object: nil)
        
        fightController.gameLoaded()
    }

    @objc func planetAssigningShipSelected(_ notification: Notification){
        fightController.planetAssigningShipSelected(notification)
    }
    
    @objc func planetToBeAttackingFromSelected(_ notification: Notification){
        fightController.planetToBeAttackingFromSelected(notification)
    }
    
    @objc func planetGettingAttackedSelected(_ notification: Notification){
        fightController.planetGettingAttackedSelected(notification)
    }
    
    @objc func currentPlayerAttack(){
        fightController.currentPlayerAttack()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }
    
    private func addChildVCs() {
        addChild(localMultiplayerVC)
        addChild(gameInteractionVC)
        
        view.addSubview(localMultiplayerVC.view)
        view.addSubview(gameInteractionVC.view)
        
        localMultiplayerVC.view.frame = CGRect(x: 0,
                                               y: view.frame.size.height-750-view.safeAreaInsets.bottom,
                                               width: view.frame.size.width,
                                               height: view.frame.size.height * 0.61)
        gameInteractionVC.view.frame = CGRect(x: 0,
                                              y: view.frame.size.height-1070-view.safeAreaInsets.bottom,
                                              width: view.frame.size.width, //834 is width of the iPad exactly
                                              height: view.frame.size.height * 0.25)
        
        
        localMultiplayerVC.didMove(toParent: self)
        gameInteractionVC.didMove(toParent: self)
        
    }
}

enum GameStage {
    case gameLoading
    case playerAssigningShips
    case playerChooseAction
    case playerAttackingChoosingPlanetToAttackFrom
    case playerAttackingChoosingPlanetToAttack
}

struct Player {
    var name: String
    var colour: UIColor
    var unassignedShipCount: Int
}

struct PlanetState {
    var ownerPlayer: Int
    var numberOfShips: Int
}

class GameState {
    var players: [Player] = [
                    Player(name: "Player 1", colour: .orange, unassignedShipCount: 6),
                    Player(name: "Player 2", colour: .blue, unassignedShipCount: 6)]
    
    var currentPlayer: Int = 0
    
    var planets: [PlanetState] = [
                    PlanetState(ownerPlayer: 0, numberOfShips: 0),
                    PlanetState(ownerPlayer: 1, numberOfShips: 0),
                    PlanetState(ownerPlayer: 0, numberOfShips: 0),
                    PlanetState(ownerPlayer: 1, numberOfShips: 0)]
    
    var gameStage: GameStage = .gameLoading
}
