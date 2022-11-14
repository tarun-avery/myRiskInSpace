//
//  localMultiplayer.swift
//  riskInSpace
//
//  Created by Tarun Avery on 19/07/2022.
//

import UIKit

class PlanetsViewController: UIViewController {
    
    var gameState: GameState
    var notificationCenter: NotificationCenter

    private var planets: [UIImageView] = []
    private var planetLabels: [UILabel] = []
    
    init(gameState: inout GameState, notificationCenter : NotificationCenter) {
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
        
        notificationCenter.addObserver(self, selector: #selector(playersTurnStarted), name: .playersTurnStarted, object: nil)
        
        // ship assign
        notificationCenter.addObserver(self, selector: #selector(shipAssignedToPlanet), name: .shipAssignedToPlanet, object: nil)
        notificationCenter.addObserver(self, selector: #selector(playerChoosingWhereToAssignShip), name: .playerChoosingWhereToAssignShip, object: nil)
        
        // battle
        notificationCenter.addObserver(self, selector: #selector(playerChoosingWhereToAttackFrom), name: .playerChoosingWhereToAttackFrom, object: nil)
        notificationCenter.addObserver(self, selector: #selector(playerChoosingWhereToAttack), name: .playerChoosingWhereToAttack, object: nil)
        notificationCenter.addObserver(self, selector: #selector(battleStarted), name: .battleStarted, object: nil)
        notificationCenter.addObserver(self, selector: #selector(battleCompleted), name: .battleCompleted, object: nil)
        
        //move
        notificationCenter.addObserver(self, selector: #selector(playerChoosingWhereToMoveFrom), name: .playerChoosingWhereToMoveFrom, object: nil)
        notificationCenter.addObserver(self, selector: #selector(playerChoosingWhereToMoveTo), name: .playerChoosingWhereToMoveTo, object: nil)
        notificationCenter.addObserver(self, selector: #selector(moveDone), name: .moveDone, object: nil)
    }
    
    @objc func playersTurnStarted() {
        removeHighlightFromAllPlanets()
    }
    
    @objc func playerChoosingWhereToAssignShip() {
        highlightCurrentPlayersPlanets(minimumShipCount: 0)
    }
    
    @objc func shipAssignedToPlanet() {
        updatePlanetShipCounts()
    }
    
    @objc func playerChoosingWhereToAttackFrom() {
        highlightCurrentPlayersPlanets(minimumShipCount: 1)
    }
    
    @objc func playerChoosingWhereToAttack() {
        highlightOtherPlayersPlanets()
    }
    
    @objc func battleStarted() {
        removeHighlightFromAllPlanets()
    }
    
    @objc func battleCompleted() {
        updatePlanetOwners()
        updatePlanetShipCounts()
    }
    
    @objc func playerChoosingWhereToMoveFrom(){
        highlightCurrentPlayersPlanets(minimumShipCount: 2)
    }
    
    @objc func playerChoosingWhereToMoveTo(){
        highlightCurrentPlayersPlanets(minimumShipCount: 0)
    }
    @objc func moveDone(){
        removeHighlightFromAllPlanets()
        updatePlanetShipCounts()
    }
    
    
    fileprivate func updatePlanetShipCounts() {
        for (planetStateIndex, planetState) in gameState.planets.enumerated(){
            planetLabels[planetStateIndex].text = String(planetState.numberOfShips)
        }
    }
    
    fileprivate func updatePlanetOwners() {
        for (planetIndex, planetLabel) in planetLabels.enumerated(){
            let planet = gameState.planets[planetIndex]
            planetLabel.backgroundColor = gameState.players[planet.ownerPlayer].colour
        }
    }
    
    fileprivate func removeHighlightFromAllPlanets() {
        for planetIndex in 0...planets.count - 1 {
            planets[planetIndex].layer.borderColor = UIColor.white.cgColor
            planets[planetIndex].layer.borderWidth = 5
        }
    }
    
    fileprivate func highlightCurrentPlayersPlanets(minimumShipCount: Int) {
        for (planetIndex, planetState) in gameState.planets.enumerated(){
            if (gameState.currentPlayer == planetState.ownerPlayer && gameState.planets[planetIndex].numberOfShips >= minimumShipCount) {
                planets[planetIndex].layer.borderColor = UIColor.green.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }else {
                planets[planetIndex].layer.borderColor = UIColor.red.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }
        }
    }
    
    fileprivate func highlightOtherPlayersPlanets() {
        for (planetIndex, planetState) in gameState.planets.enumerated(){
            if (gameState.currentPlayer == planetState.ownerPlayer) {
                planets[planetIndex].layer.borderColor = UIColor.red.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }else {
                planets[planetIndex].layer.borderColor = UIColor.green.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }
        }
    }
    
    
    @objc func planetTapped(tapGestureRecognizer: UITapGestureRecognizer) {
        let tappedImage = tapGestureRecognizer.view as! UIImageView
        let tappedPlanetIndex = tappedImage.tag
        
        notificationCenter.post(name: .planetTapped,object: nil,userInfo: ["tappedPlanetIndex": tappedPlanetIndex])
    }
    
    fileprivate func createPlanetLabel(_ planet: UIImageView, backgroundColor: UIColor, shipCount: Int) -> UILabel{
        let height = 50.0
        let width = 50.0
        let frame = CGRect(x: planet.frame.midX - width / 2.0, y: planet.frame.midY - height / 2.0, width: width, height: height)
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
    
    fileprivate func createPlanets() {
        
        let planetViewDetails = PlanetViewDetails()
        
        planets.append(createPlanet(x: 100, y: 40, diameter: planetViewDetails.planets[0].diameter, imageName: planetViewDetails.planets[0].imageName))
        planets.append(createPlanet(x: 560, y: 70, diameter: planetViewDetails.planets[1].diameter, imageName: planetViewDetails.planets[1].imageName))
        planets.append(createPlanet(x: 40, y: 430, diameter: planetViewDetails.planets[2].diameter, imageName: planetViewDetails.planets[2].imageName))
        planets.append(createPlanet(x: 460, y: 350, diameter: planetViewDetails.planets[3].diameter, imageName: planetViewDetails.planets[3].imageName))
        
        for (planetIndex, planet) in planets.enumerated(){
            let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(planetTapped(tapGestureRecognizer:)))
            planet.isUserInteractionEnabled = true
            planet.tag = planetIndex
            planet.addGestureRecognizer(tapGestureRecognizer)
            
            let planetState = gameState.planets[planetIndex]
            let owningPlayer = gameState.players[planetState.ownerPlayer]
            
            let planetLabel = createPlanetLabel(planets[planetIndex], backgroundColor: owningPlayer.colour, shipCount: planetState.numberOfShips)
            
            planetLabels.append(planetLabel)
        }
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
}
