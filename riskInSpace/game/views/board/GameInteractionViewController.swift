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
    var notificationCenter: NotificationCenter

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
    
    private let mainLabel: UILabel = {
        let playerTurnLabel = UILabel()
        playerTurnLabel.text = "Player 1's turn"
        playerTurnLabel.backgroundColor = .black
        playerTurnLabel.textColor = .white
        playerTurnLabel.textAlignment = .center
        playerTurnLabel.font = playerTurnLabel.font.withSize(30)
        return playerTurnLabel
    }()
    
    private let subLabel: UILabel = {
        let AssignShipLabel = UILabel()
        AssignShipLabel.text = "Number of ships remaining to assign..."
        AssignShipLabel.backgroundColor = .black
        AssignShipLabel.textColor = .systemTeal
        AssignShipLabel.textAlignment = .center
        AssignShipLabel.font = AssignShipLabel.font.withSize(30)
        return AssignShipLabel
    }()
    
    init(gameState: inout GameState, notificationCenter : NotificationCenter) {
        self.gameState = gameState
        self.notificationCenter = notificationCenter
        
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        
        view = UIView()
        view.backgroundColor = .darkGray
        
        finishTurnButton.addTarget(self,action: #selector(finishTurnButtonTap),for: .touchUpInside)
        moveButton.addTarget(self,action: #selector(moveButtonTap), for: .touchUpInside)
        attackButton.addTarget(self, action: #selector(attackButtonTap),for: .touchUpInside)
        
        view.addSubview(mainLabel)
        view.addSubview(finishTurnButton)
        view.addSubview(attackButton)
        view.addSubview(moveButton)
        view.addSubview(subLabel)
        
        notificationCenter.addObserver(self, selector: #selector(playerChoosingWhereToMoveFrom), name: .playerChoosingWhereToMoveFrom, object: nil)
        
        notificationCenter.addObserver(self, selector: #selector(playerChoosingWhereToMoveTo), name: .playerChoosingWhereToMoveTo, object: nil)
        
        notificationCenter.addObserver(self, selector: #selector(moveDone), name: .moveDone, object: nil)
        
        
        notificationCenter.addObserver(self,selector: #selector(playerChoosingWhereToAttackFrom),name: .playerChoosingWhereToAttackFrom,object: nil)
        
        notificationCenter.addObserver(self,selector: #selector(playerChoosingWhereToAttack),name:.playerChoosingWhereToAttack,object: nil)
        
        notificationCenter.addObserver(self,selector: #selector(playerChoosingWhereToAssignShip),name: .playerChoosingWhereToAssignShip,object: nil)
        
        notificationCenter.addObserver(self,selector: #selector(gameCompleted),name: .gameCompleted,object: nil)
        
        notificationCenter.addObserver(self,selector: #selector(playersTurnStarted),name: .playersTurnStarted,object: nil)

        hidePlayerActionButtons()
    }
    
    @objc func playersTurnStarted () {
        showPlayerActionButtons()

        subLabel.isHidden = true
        mainLabel.text = "\(gameState.players[gameState.currentPlayer].name)'s turn"
    }
    
    @objc func playerChoosingWhereToAssignShip() {
        hidePlayerActionButtons()

        subLabel.isHidden = false
        subLabel.text = "\(gameState.players[gameState.currentPlayer].name) has \(gameState.players[gameState.currentPlayer].unassignedShipCount) remaining ships to assign"
        mainLabel.text = "\(gameState.players[gameState.currentPlayer].name) assign ship "
    }
    
    
    @objc func gameCompleted() {
        hidePlayerActionButtons()

        subLabel.isHidden = true
        mainLabel.text = "\(gameState.players[gameState.currentPlayer].name) WINS!"
    }
    
    @objc func playerChoosingWhereToAttackFrom(_ notification: Notification) {
        mainLabel.text = "\(gameState.players[gameState.currentPlayer].name): Select planet to attack from"
    }

    @objc func playerChoosingWhereToAttack(_ notification: Notification) {
        mainLabel.text = "\(gameState.players[gameState.currentPlayer].name): Select planet to attack"
    }
    
    @objc func playerChoosingWhereToMoveFrom(_ notification: Notification) {
        mainLabel.text = "\(gameState.players[gameState.currentPlayer].name): Select planet to move from"
    }
    
    
    @objc func playerChoosingWhereToMoveTo(_ notification: Notification) {
        mainLabel.text = "\(gameState.players[gameState.currentPlayer].name): Select planet to move to"
    }
    
    @objc func moveDone(_ notification: Notification) {
        showPlayerActionButtons()
    }
    
    
    @objc func finishTurnButtonTap() {
        hidePlayerActionButtons()
        subLabel.isHidden = true
        
        notificationCenter.post(name: .playerActionEndTurnTapped,object: nil,userInfo: nil)
    }
    
    @objc func attackButtonTap() {
        hidePlayerActionButtons()
        subLabel.isHidden = true
        
        notificationCenter.post(name: .playerActionAttackTapped,object: nil,userInfo: nil)
    }
    
    @objc func moveButtonTap() {
        hidePlayerActionButtons()
        subLabel.isHidden = true
        
        notificationCenter.post(name: .playerActionMoveTapped, object: nil,userInfo: nil)
    }
    
    fileprivate func hidePlayerActionButtons() {
        moveButton.isHidden = true
        attackButton.isHidden = true
        finishTurnButton.isHidden = true
    }

    fileprivate func showPlayerActionButtons() {
        if gameState.currentPlayerCanMove() == true{
            moveButton.isHidden = false

        }
        attackButton.isHidden = false
        finishTurnButton.isHidden = false
    }

    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        mainLabel.frame = CGRect(x: 20,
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
        
        subLabel.frame = CGRect(x: 20,
                                       y: view.frame.size.height-140-view.safeAreaInsets.bottom,
                                       width: view.frame.size.width-40,
                                       height: 50)
    }
}



