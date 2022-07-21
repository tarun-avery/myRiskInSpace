//
//  Events.swift
//  riskInSpace
//
//  Created by Tarun Avery on 21/07/2022.
//

import Foundation

extension Notification.Name {
    public static let fightCompleted = Notification.Name(rawValue: "fightCompleted")
    public static let planetToBeAttackingFromSelected = Notification.Name(rawValue: "planetToBeAttackingFromSelected")
    public static let planetGettingAttackedSelected = Notification.Name(rawValue: "planetGettingAttackedSelected")
    public static let gameComplete = Notification.Name(rawValue: "gameComplete")
    public static let currentPlayerAttack = Notification.Name(rawValue: "currentPlayerAttack")
}

