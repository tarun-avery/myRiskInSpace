//
//  PlayLMGameViewController.swift
//  riskInSpace
//
//  Created by Tarun Avery on 20/07/2022.
//

import UIKit

class PlayLMGameViewController: UIViewController {
    

    var gameState = GameState()
    

    private lazy var localMultiplayerVC = LocalMultiplayerViewController(gameState: &gameState)
    private lazy var gameInteractionVC = GameInteractionViewController(gameState: &gameState)
    private lazy var flightController = FightController(gameState: &gameState, notificationCenter: NotificationCenter.default)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addChildVCs()
        
        NotificationCenter.default.addObserver(self, selector: #selector(currentPlayerAttack), name: Notification.Name("currentPlayerAttack"), object: nil)
     
        NotificationCenter.default.addObserver(self, selector: #selector(planetToBeAttackingFromSelected), name: Notification.Name("planetToBeAttackingFromSelected"), object: nil)

        NotificationCenter.default.addObserver(self, selector: #selector(planetGettingAttackedSelected), name: Notification.Name("planetGettingAttackedSelected"), object: nil)


    }
    @objc func planetToBeAttackingFromSelected(_ notification: Notification){
        flightController.planetToBeAttackingFromSelected(notification)
    }
    
    @objc func planetGettingAttackedSelected(_ notification: Notification){
        flightController.planetGettingAttackedSelected(notification)
    }
    
    @objc func currentPlayerAttack(){
        flightController.currentPlayerAttack()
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
    case playerChooseAction
    case playerAttackingChoosingPlanetToAttackFrom
    case playerAttackingChoosingPlanetToAttack
}

struct Player {
    var name: String
    var colour: UIColor
}

struct PlanetState {
    var ownerPlayer: Int
    var numberOfShips: Int
}

class GameState {
    var players: [Player] = [
                    Player(name: "Player 1", colour: .orange),
                    Player(name: "Player 2", colour: .blue)]
    var currentPlayer: Int = 0
    
    var planets: [PlanetState] = [
                    PlanetState(ownerPlayer: 0, numberOfShips: 3),
                    PlanetState(ownerPlayer: 1, numberOfShips: 3),
                    PlanetState(ownerPlayer: 0, numberOfShips: 3),
                    PlanetState(ownerPlayer: 1, numberOfShips: 3)
                ]
    
    var gameStage: GameStage = .playerChooseAction
    
}
