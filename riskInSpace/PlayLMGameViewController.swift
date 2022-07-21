//
//  PlayLMGameViewController.swift
//  riskInSpace
//
//  Created by Tarun Avery on 20/07/2022.
//

import UIKit

class PlayLMGameViewController: UIViewController {
    

    var gameState = GameState(
        players: [
            Player(name: "Player 1", colour: .orange),
            Player(name: "Player 2", colour: .blue)],
        currentPlayer: 0,
        planets: [
            PlanetState(ownerPlayer: 0, numberOfShips: 3),
            PlanetState(ownerPlayer: 1, numberOfShips: 3),
            PlanetState(ownerPlayer: 0, numberOfShips: 3),
            PlanetState(ownerPlayer: 1, numberOfShips: 3)
        ]
    )

    private lazy var localMultiplayerVC = localMultiplayer(gameState: gameState)
    private lazy var gameInteractionVC = GameInteractionViewController(gameState: gameState)

    override func viewDidLoad() {
        super.viewDidLoad()
        addChildVCs()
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


struct Player {
    var name: String
    var colour: UIColor
}

struct PlanetState {
    var ownerPlayer: Int
    var numberOfShips: Int
}

struct GameState {
    var players: [Player]
    var currentPlayer: Int
    
    var planets: [PlanetState]
}
