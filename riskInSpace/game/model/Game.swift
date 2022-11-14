//
//  Domain.swift
//  riskInSpace
//
//  Created by Tarun Avery on 08/11/2022.
//

import Foundation
import UIKit
import GameplayKit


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
    
    static var initialNumberOfShips = 2

    var players: [Player] = [
                    Player(name: "Player 1", colour: .orange, unassignedShipCount: initialNumberOfShips),
                    Player(name: "Player 2", colour: .blue, unassignedShipCount: initialNumberOfShips)]
    
    var currentPlayer: Int = 0
    
    var planets: [PlanetState] = [
                    PlanetState(ownerPlayer: 0, numberOfShips: 0),
                    PlanetState(ownerPlayer: 1, numberOfShips: 0),
                    PlanetState(ownerPlayer: 0, numberOfShips: 0),
                    PlanetState(ownerPlayer: 1, numberOfShips: 0)]
    
    var gameStage: GameStage = .gameLoading
    
    func selectNextPlayer(){
        currentPlayer = currentPlayer + 1
        if(currentPlayer >= players.count) {
            currentPlayer = 0
        }
    }

    func currentPlayerOccupiesPlanet(planetIndex: Int) -> Bool {
        return currentPlayer == planets[planetIndex].ownerPlayer
    }

    func currentPlayerCanMove () -> Bool {
        var planetHasEnoughShips = false
        var planetCount = 0
        for planet in planets {
            if(planet.ownerPlayer == currentPlayer) {
                planetCount += 1
                if(planet.numberOfShips>1 ) {
                    planetHasEnoughShips = true
                }
            }
        }
        print("currentPlayerCanMove \(currentPlayer)\(planetHasEnoughShips)\(planetCount)")
        return planetHasEnoughShips == true && planetCount>1
    }
}

