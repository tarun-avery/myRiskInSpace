//
//  Planets.swift
//  riskInSpace
//
//  Created by Tarun Avery on 09/11/2022.
//

import Foundation

struct PlanetView {
    var diameter: Int
    var imageName: String
}

class PlanetViewDetails {
    
    var planets: [PlanetView] = [
        PlanetView(diameter: 330, imageName: "sun"),
        PlanetView(diameter: 200, imageName: "moon"),
        PlanetView(diameter: 280, imageName: "navyClouds"),
        PlanetView(diameter: 340, imageName: "neptune"),
    ]
}
