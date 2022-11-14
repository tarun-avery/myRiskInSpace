//
//  localMultiplayer.swift
//  riskInSpace
//
//  Created by Tarun Avery on 19/07/2022.
//

import UIKit

class BattleViewController: UIViewController {
    
    var gameState: GameState
    var notificationCenter: NotificationCenter

    let planetViewDetails = PlanetViewDetails()
    
    private var planets: [UIImageView] = []
    private var planetLabels: [UILabel] = []
    
    private let lableHeight = 50.0
    private let lableWidth = 50.0
    
    private let planetPositionX = [220, 620]
    private let planetPositionY = [180, 180]
    
    init(gameState: inout GameState, notificationCenter: NotificationCenter) {
        self.gameState = gameState
        self.notificationCenter = notificationCenter

        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        createPlanets()
        
        notificationCenter.addObserver(self, selector: #selector(battleStarted), name: .battleStarted, object: nil)
        notificationCenter.addObserver(self, selector: #selector(battleCompleted), name: .battleCompleted, object: nil)
    }
    
    
    @objc func battleStarted(_ notification: Notification) {
        
        let planetAttackedFromIndex = notification.userInfo!["planetAttackedFromIndex"] as! Int
        let planetAttackedToIndex = notification.userInfo!["planetAttackedToIndex"] as! Int
        
        
        updatePlanetImage(planetIndex: 0, planetAttackedFromIndex: planetAttackedFromIndex)
        updatePlanetImage(planetIndex: 1, planetAttackedFromIndex: planetAttackedToIndex)
        
        updatePlanetShipCounts(planetAttackedFromIndex: planetAttackedFromIndex, planetAttackedToIndex: planetAttackedToIndex)
        updatePlanetOwners(planetAttackedFromIndex: planetAttackedFromIndex, planetAttackedToIndex: planetAttackedToIndex)
        
    }
    
    @objc func battleCompleted() {
        //        updatePlanetOwners()
        //        updatePlanetShipCounts()
    }
    
    fileprivate func updatePlanetOwners(planetAttackedFromIndex: Int, planetAttackedToIndex: Int) {
        let planetFrom = gameState.planets[planetAttackedFromIndex]
        planetLabels[0].backgroundColor = gameState.players[planetFrom.ownerPlayer].colour

        let planetTo = gameState.planets[planetAttackedToIndex]
        planetLabels[1].backgroundColor = gameState.players[planetTo.ownerPlayer].colour
    }
    
    fileprivate func updatePlanetShipCounts(planetAttackedFromIndex: Int, planetAttackedToIndex: Int) {
        planetLabels[0].text = String(gameState.planets[planetAttackedFromIndex].numberOfShips)
        planetLabels[1].text = String(gameState.planets[planetAttackedToIndex].numberOfShips)
    }
    
    
    fileprivate func createPlanets() {
        planets.append(createPlanet(x: planetPositionX[0], y: planetPositionY[0], diameter: planetViewDetails.planets[0].diameter, imageName: planetViewDetails.planets[0].imageName))
        planets.append(createPlanet(x: planetPositionX[1], y: planetPositionY[1], diameter: planetViewDetails.planets[1].diameter, imageName: planetViewDetails.planets[1].imageName))
        
        for (planetIndex, planet) in planets.enumerated(){
            planet.isUserInteractionEnabled = true
            planet.tag = planetIndex
            
            let planetState = gameState.planets[planetIndex]
            let owningPlayer = gameState.players[planetState.ownerPlayer]
            
            let planetLabel = createPlanetLabel(planets[planetIndex], backgroundColor: owningPlayer.colour, shipCount: planetState.numberOfShips)
            
            planetLabels.append(planetLabel)
        }
    }
    
    fileprivate func createPlanetLabel(_ planet: UIImageView, backgroundColor: UIColor, shipCount: Int) -> UILabel{
        let frame = CGRect(x: planet.frame.midX - lableWidth / 2.0, y: planet.frame.midY - lableHeight / 2.0, width: lableWidth, height: lableHeight)
        let planetLabel = UILabel(frame: frame)
        planetLabel.text = String(shipCount)
        planetLabel.backgroundColor = backgroundColor
        planetLabel.textColor = .white
        planetLabel.font = planetLabel.font.withSize(50)
        planetLabel.textAlignment = .center
        planetLabel.layer.borderWidth = 5
        planetLabel.layer.borderColor = UIColor.white.cgColor
        view.addSubview(planetLabel)
        return planetLabel
    }
    
    fileprivate func createPlanet(x: Int, y: Int, diameter: Int, imageName: String) -> UIImageView {
        let imageView = UIImageView()
        imageView.frame = CGRect(x: x, y: y, width: diameter, height: diameter)
        imageView.contentMode = .scaleAspectFill
        imageView.layer.borderWidth = 4
        imageView.layer.borderColor = UIColor.white.cgColor
        imageView.layer.masksToBounds = false
        imageView.layer.cornerRadius = imageView.frame.size.width / 2
        imageView.clipsToBounds = true
        view.addSubview(imageView)
        
        //Image caching
        let myImage = UIImage(named: imageName)
        imageView.image = myImage
        return imageView
    }
    
    fileprivate func updatePlanetImage(planetIndex: Int, planetAttackedFromIndex: Int) {
        let planet = planets[planetIndex]
        
        planet.frame = CGRect(
            x: planetPositionX[planetIndex] - planetViewDetails.planets[planetAttackedFromIndex].diameter/2,
            y: planetPositionY[planetIndex] - planetViewDetails.planets[planetAttackedFromIndex].diameter/2,
            width: planetViewDetails.planets[planetAttackedFromIndex].diameter,
            height: planetViewDetails.planets[planetAttackedFromIndex].diameter)
        planet.image = UIImage(named: planetViewDetails.planets[planetAttackedFromIndex].imageName)
        planet.layer.cornerRadius = planet.frame.size.width / 2
        
        planetLabels[planetIndex].frame = CGRect(
            x: planet.frame.midX - lableWidth / 2.0,
            y: planet.frame.midY - lableHeight / 2.0,
            width: lableWidth,
            height: lableHeight)
    }

}
