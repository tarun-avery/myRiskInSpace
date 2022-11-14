//
//  Events.swift
//  riskInSpace
//
//  Created by Tarun Avery on 21/07/2022.
//

import Foundation

extension Notification.Name {


    public static let playersTurnStarted = Notification.Name(rawValue: "playersTurnStarted")

    public static let planetTapped = Notification.Name(rawValue: "planetTapped")

    // assign events
    public static let playerChoosingWhereToAssignShip = Notification.Name(rawValue: "playerChoosingWhereToAssignShip")
    public static let shipAssignedToPlanet = Notification.Name(rawValue: "shipAssignedToPlanet")

    
    
    // player actions
    public static let playerActionAttackTapped = Notification.Name(rawValue: "playerActionAttackTapped")
    public static let playerActionMoveTapped = Notification.Name(rawValue: "playerActionMoveTapped")
    public static let playerActionEndTurnTapped = Notification.Name(rawValue: "playerActionEndTurnTapped")

    
    
    // battle events
    public static let playerChoosingWhereToAttackFrom = Notification.Name(rawValue: "playerChoosingWhereToAttackFrom")
    public static let playerChoosingWhereToAttack = Notification.Name(rawValue: "playerChoosingWhereToAttack")
    public static let battleStarted = Notification.Name(rawValue: "battleStarted")
    public static let battleCompleted = Notification.Name(rawValue: "battleCompleted")
    
    // move events
    public static let playerChoosingWhereToMoveFrom = Notification.Name(rawValue: "playerChoosingWhereToMoveFrom")
    public static let playerChoosingWhereToMoveTo = Notification.Name(rawValue: "playerChoosingWhereToMoveTo")
    public static let moveDone = Notification.Name(rawValue: "moveDone")



    public static let gameCompleted = Notification.Name(rawValue: "gameCompleted")
}

