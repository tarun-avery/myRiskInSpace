//
//  gameInteractionViewController.swift
//  riskInSpace
//
//  Created by Tarun Avery on 20/07/2022.
//

import UIKit
import GameplayKit

class BattleInteractionViewController: UIViewController {
    
    var gameState: GameState
    var notificationCenter: NotificationCenter

    private let finishBattleButton: UIButton = {
        let finishTurnButton = UIButton()
        finishTurnButton.backgroundColor = .black
        finishTurnButton.setTitle("Finish Fight", for: .normal)
        finishTurnButton.setTitleColor(.white, for: .normal)
        return finishTurnButton
    }()
    
    private let mainLabel: UILabel = {
        let playerTurnLabel = UILabel()
        playerTurnLabel.text = ""
        playerTurnLabel.backgroundColor = .black
        playerTurnLabel.textColor = .white
        playerTurnLabel.textAlignment = .center
        playerTurnLabel.font = playerTurnLabel.font.withSize(30)
        return playerTurnLabel
    }()
    
    private let subLabel: UILabel = {
        let AssignShipLabel = UILabel()
        AssignShipLabel.text = ""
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
        
        finishBattleButton.addTarget(self,action: #selector(finishBattleButtonTap),for: .touchUpInside)
        
        view.addSubview(mainLabel)
        view.addSubview(subLabel)

        view.addSubview(finishBattleButton)

        
        notificationCenter.addObserver(self,selector: #selector(battleStarted),name: .battleStarted,object: nil)

    }
    
    @objc func battleStarted () {
        subLabel.isHidden = true
        mainLabel.text = "\(gameState.players[gameState.currentPlayer].name) is fighting!"
    }
    
    @objc func finishBattleButtonTap() {
        notificationCenter.post(name: .battleCompleted,object: nil,userInfo: nil)
    }
    
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        mainLabel.frame = CGRect(x: 20,
                                       y: view.frame.size.height-280-view.safeAreaInsets.bottom,
                                       width: view.frame.size.width-40,
                                       height: 50)
        
        finishBattleButton.frame = CGRect(x: 20,
                                        y: view.frame.size.height-70-view.safeAreaInsets.bottom,
                                        width: view.frame.size.width - 680,
                                        height: 50)
        
        subLabel.frame = CGRect(x: 20,
                                       y: view.frame.size.height-140-view.safeAreaInsets.bottom,
                                       width: view.frame.size.width-40,
                                       height: 50)
    }
}



