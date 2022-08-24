//
//  Events.swift
//  riskInSpace
//
//  Created by Tarun Avery on 21/07/2022.
//

import Foundation

extension Notification.Name {
    public static let planetAssigningShipSelected = Notification.Name(rawValue: "planetAssigningShipSelected")
    public static let planetAssigningShipAssigned = Notification.Name(rawValue: "planetAssigningShipAssigned")

    public static let startNextPlanetAssign = Notification.Name(rawValue: "startNextPlanetAssign")

    public static let startPlayersTurn = Notification.Name(rawValue: "startPlayersTurn")

    public static let currentPlayerAttack = Notification.Name(rawValue: "currentPlayerAttack")

    public static let planetToBeAttackingFromSelected = Notification.Name(rawValue: "planetToBeAttackingFromSelected")
    public static let planetGettingAttackedSelected = Notification.Name(rawValue: "planetGettingAttackedSelected")

    public static let fightCompleted = Notification.Name(rawValue: "fightCompleted")

    public static let gameComplete = Notification.Name(rawValue: "gameComplete")

}

