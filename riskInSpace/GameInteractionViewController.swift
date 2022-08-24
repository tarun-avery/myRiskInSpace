//
//  gameInteractionViewController.swift
//  riskInSpace
//
//  Created by Tarun Avery on 20/07/2022.
//

import UIKit
import GameplayKit

class GameInteractionViewController: UIViewController {
    
    var gameState: GameState
    
    private let finishTurnButton: UIButton = {
        let finishTurnButton = UIButton()
        finishTurnButton.backgroundColor = .black
        finishTurnButton.setTitle("Finish Turn", for: .normal)
        finishTurnButton.setTitleColor(.white, for: .normal)
        return finishTurnButton
    }()
    
    private let attackButton: UIButton = {
        let attackButton = UIButton()
        attackButton.backgroundColor = .black
        attackButton.setTitle("Attack", for: .normal)
        attackButton.setTitleColor(.white, for: .normal)
        
        return attackButton
    }()
    
    private let moveButton: UIButton = {
        let moveButton = UIButton()
        moveButton.backgroundColor = .black
        moveButton.setTitle("Move", for: .normal)
        moveButton.setTitleColor(.white, for: .normal)
        
        return moveButton
    }()
    
    private let playerTurnLabel: UILabel = {
        let playerTurnLabel = UILabel()
        playerTurnLabel.text = "Player 1's turn"
        playerTurnLabel.backgroundColor = .black
        playerTurnLabel.textColor = .white
        playerTurnLabel.textAlignment = .center
        playerTurnLabel.font = playerTurnLabel.font.withSize(30)
        return playerTurnLabel
    }()
    
    private let AssignShipLabel: UILabel = {
        let AssignShipLabel = UILabel()
        AssignShipLabel.text = "Number of ships remaining to assign..."
        AssignShipLabel.backgroundColor = .black
        AssignShipLabel.textColor = .systemTeal
        AssignShipLabel.textAlignment = .center
        AssignShipLabel.font = AssignShipLabel.font.withSize(30)
        return AssignShipLabel
    }()
    
    init(gameState: inout GameState) {
        self.gameState = gameState
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {

        view = UIView()
        view.backgroundColor = .darkGray
        
        finishTurnButton.addTarget(self,
                                   action: #selector(finishTurnButtonTap),
                                   for: .touchUpInside)
        moveButton.addTarget(self,
                             action: #selector(moveButtonTap),
                             for: .touchUpInside)
        attackButton.addTarget(self,
                               action: #selector(attackButtonTap),
                               for: .touchUpInside)
        
        view.addSubview(playerTurnLabel)
        view.addSubview(finishTurnButton)
        view.addSubview(attackButton)
        view.addSubview(moveButton)
        view.addSubview(AssignShipLabel)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(attackPlanetSelected),
                                               name: .planetToBeAttackingFromSelected,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(planetToBeAttackedSelected),
                                               name:.planetGettingAttackedSelected,
                                               object: nil)
        // todo planet to be assigned selected
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(startNextPlanetAssign),
                                               name: .startNextPlanetAssign,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(fightCompleted),
                                               name: .fightCompleted,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(gameComplete),
                                               name: .gameComplete,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(startPlayersTurn),
                                               name: .startPlayersTurn,
                                               object: nil)

        // set the initial game view
        moveButton.isHidden = true
        attackButton.isHidden = true
        finishTurnButton.isHidden = true
        
    }
    
    @objc func startPlayersTurn () {
        moveButton.isHidden = false
        attackButton.isHidden = false
        finishTurnButton.isHidden = false
        AssignShipLabel.isHidden = true
        playerTurnLabel.text = "\(gameState.players[gameState.currentPlayer].name)'s turn"
    }

    @objc func startNextPlanetAssign() {
//        NotificationCenter.default.post(name: .planetAssigningShipSelected, object: nil)
        moveButton.isHidden = true
        attackButton.isHidden = true
        finishTurnButton.isHidden = true
        AssignShipLabel.isHidden = false
        AssignShipLabel.text = "\(gameState.players[gameState.currentPlayer].name) has \(gameState.players[gameState.currentPlayer].unassignedShipCount) remaining ships to assign"
        playerTurnLabel.text = "\(gameState.players[gameState.currentPlayer].name) assign ship "        
    }

    
    @objc func gameComplete() {
        moveButton.isHidden = true
        attackButton.isHidden = true
        finishTurnButton.isHidden = true
        AssignShipLabel.isHidden = true
        playerTurnLabel.text = "\(gameState.players[gameState.currentPlayer].name) WINS!"
    }
    
    @objc func fightCompleted() {
        moveButton.isHidden = false
        attackButton.isHidden = false
        finishTurnButton.isHidden = false
        AssignShipLabel.isHidden = true
        playerTurnLabel.text = "\(gameState.players[gameState.currentPlayer].name)'s turn"    }
    
    @objc func planetToBeAttackedSelected(_ notification: Notification) {
        playerTurnLabel.text = "\(gameState.players[gameState.currentPlayer].name): Attacking..."
        gameState.gameStage = GameStage.playerChooseAction
    }
    
    @objc func attackPlanetSelected(_ notification: Notification) {
        playerTurnLabel.text = "\(gameState.players[gameState.currentPlayer].name): Select planet to attack"
    }
    
    @objc func finishTurnButtonTap() {
        gameState.currentPlayer = gameState.currentPlayer + 1
        if(gameState.currentPlayer >= gameState.players.count) {
            gameState.currentPlayer = 0
        }
        
        playerTurnLabel.text = "\(gameState.players[gameState.currentPlayer].name)'s turn"
        
    }
    
    @objc func attackButtonTap() {
        NotificationCenter.default.post(name: .currentPlayerAttack, object: nil)
        moveButton.isHidden = true
        attackButton.isHidden = true
        finishTurnButton.isHidden = true
        AssignShipLabel.isHidden = true
        playerTurnLabel.text = "\(gameState.players[gameState.currentPlayer].name): Select planet to attack from"
        gameState.gameStage = GameStage.playerAttackingChoosingPlanetToAttackFrom

    }
    
    @objc func moveButtonTap() {
        print("Move button tap")
//      No FUNCTION YET
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerTurnLabel.frame = CGRect(x: 20,
                                       y: view.frame.size.height-280-view.safeAreaInsets.bottom,
                                       width: view.frame.size.width-40,
                                       height: 50)
        attackButton.frame = CGRect(x: 20,
                                    y: view.frame.size.height-210-view.safeAreaInsets.bottom,
                                    width: view.frame.size.width-680,
                                    height: 50)
        moveButton.frame = CGRect(x: 20,
                                  y: view.frame.size.height-140-view.safeAreaInsets.bottom,
                                  width: view.frame.size.width-680,
                                  height: 50)
        finishTurnButton.frame = CGRect(x: 20,
                                        y: view.frame.size.height-70-view.safeAreaInsets.bottom,
                                        width: view.frame.size.width - 680,
                                        height: 50)
        AssignShipLabel.frame = CGRect(x: 20,
                                       y: view.frame.size.height-140-view.safeAreaInsets.bottom,
                                       width: view.frame.size.width-40,
                                       height: 50)
    }
    
    
}



