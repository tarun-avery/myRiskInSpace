//
//  PlayLMGameViewController.swift
//  riskInSpace
//
//  Created by Tarun Avery on 20/07/2022.
//

import UIKit

class ParentViewController: UIViewController {
    
    var gameState = GameState()
    let notificationCenter = NotificationCenter()
    
    private lazy var gameInteractionVC = GameInteractionViewController(gameState: &gameState, notificationCenter: notificationCenter)
    private lazy var planetsViewController = PlanetsViewController(gameState: &gameState, notificationCenter: notificationCenter)
    
    private lazy var battleInteractionViewController = BattleInteractionViewController(gameState: &gameState, notificationCenter: notificationCenter)
    private lazy var battleViewController = BattleViewController(gameState: &gameState, notificationCenter: notificationCenter)
    
    private lazy var gameController = GameController(gameState: &gameState, notificationCenter: notificationCenter)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addChildVCs()
        
        gameController.gameLoaded()

        notificationCenter.addObserver(self,selector: #selector(battleStarted),name: .battleStarted,object: nil)
        notificationCenter.addObserver(self,selector: #selector(battleCompleted),name: .battleCompleted,object: nil)
    }
    
    @objc func battleStarted() {
        battleViewController.view.isHidden = false
        battleInteractionViewController.view.isHidden = false
        
        planetsViewController.view.isHidden = true
        gameInteractionVC.view.isHidden = true
    }
    
    @objc func battleCompleted() {
        battleViewController.view.isHidden = true
        battleInteractionViewController.view.isHidden = true
        
        planetsViewController.view.isHidden = false
        gameInteractionVC.view.isHidden = false
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }
    
    private func addChildVCs() {
        addChild(planetsViewController)
        addChild(gameInteractionVC)
        
        addChild(battleViewController)
        addChild(battleInteractionViewController)
        
        view.addSubview(gameInteractionVC.view)
        view.addSubview(planetsViewController.view)
        
        view.addSubview(battleViewController.view)
        view.addSubview(battleInteractionViewController.view)
        
        gameInteractionVC.view.frame = CGRect(x: 0,
                                              y: view.frame.size.height-1070-view.safeAreaInsets.bottom,
                                              width: view.frame.size.width, //834 is width of the iPad exactly
                                              height: view.frame.size.height * 0.25)
        
        planetsViewController.view.frame = CGRect(x: 0,
                                                  y: view.frame.size.height-750-view.safeAreaInsets.bottom,
                                                  width: view.frame.size.width,
                                                  height: view.frame.size.height * 0.61)
        
        battleInteractionViewController.view.frame = CGRect(x: 0,
                                                            y: view.frame.size.height-1070-view.safeAreaInsets.bottom,
                                                            width: view.frame.size.width, //834 is width of the iPad exactly
                                                            height: view.frame.size.height * 0.25)
        
        battleViewController.view.frame = CGRect(x: 0,
                                                 y: view.frame.size.height-750-view.safeAreaInsets.bottom,
                                                 width: view.frame.size.width,
                                                 height: view.frame.size.height * 0.61)
        
        
        gameInteractionVC.didMove(toParent: self)
        planetsViewController.didMove(toParent: self)
        
        battleInteractionViewController.didMove(toParent: self)
        battleViewController.didMove(toParent: self)
        
        
        battleViewController.view.isHidden = true
        battleInteractionViewController.view.isHidden = true
        
        planetsViewController.view.isHidden = false
        gameInteractionVC.view.isHidden = false
        
    }
}
