//
//  localMultiplayer.swift
//  riskInSpace
//
//  Created by Tarun Avery on 19/07/2022.
//

import UIKit

class PlanetsViewController: UIViewController {
    
    var gameState: GameState
    private var planets: [UIImageView] = []
    private var planetLabels: [UILabel] = []
    
    init(gameState: inout GameState) {
        self.gameState = gameState
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        createPlanets()
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(currentPlayerAttack),
                                               name: .currentPlayerAttack,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(fightCompleted),
                                               name: .fightCompleted,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(gameComplete),
                                               name: .gameComplete,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(planetAssigningShipSelected),
                                               name: .planetAssigningShipSelected,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(planetAssigningShipAssigned),
                                               name: .planetAssigningShipAssigned,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(startNextPlanetAssign),
                                               name: .startNextPlanetAssign,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(startPlayersTurn),
                                               name: .startPlayersTurn,
                                               object: nil)
    }
    
    @objc func startPlayersTurn() {
        for planetIndex in 0...planets.count - 1 {
            planets[planetIndex].layer.borderColor = UIColor.white.cgColor
            planets[planetIndex].layer.borderWidth = 5
        }
    }
    
    @objc func startNextPlanetAssign() {
        for (planetIndex, planetState) in gameState.planets.enumerated(){
            if (gameState.currentPlayer == planetState.ownerPlayer) {
                planets[planetIndex].layer.borderColor = UIColor.green.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }else {
                planets[planetIndex].layer.borderColor = UIColor.red.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }
            
        }
    }
    
    @objc func planetAssigningShipAssigned() {
        print("planetAssigningShipAssigned called")
        for (planetStateIndex, planetState) in gameState.planets.enumerated(){
            planetLabels[planetStateIndex].text = String(planetState.numberOfShips)
        }
    }
    
    @objc func currentPlayerAttack() {
        for (planetIndex, planetState) in gameState.planets.enumerated(){
            if (gameState.currentPlayer == planetState.ownerPlayer) {
                planets[planetIndex].layer.borderColor = UIColor.green.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }else {
                planets[planetIndex].layer.borderColor = UIColor.red.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }
            
        }
    }
    
    @objc func planetAssigningShipSelected() {
        for (planetIndex, planetState) in gameState.planets.enumerated(){
            if (gameState.currentPlayer == planetState.ownerPlayer) {
                planets[planetIndex].layer.borderColor = UIColor.green.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }else {
                planets[planetIndex].layer.borderColor = UIColor.red.cgColor
                planets[planetIndex].layer.borderWidth = 15
            }

        }
    }
        

//    fileprivate func assigningSpaceships() {
//        for (planetStateIndex, planetState) in gameState.planets.enumerated(){
//            let owningPlayer = gameState.players[planetState.ownerPlayer]
//
//            let planetLabel = createPlanetLabel(planets[planetStateIndex], backgroundColor: owningPlayer.colour)
//
//            planetLabels.append(planetLabel)
//
//        }
//    }
    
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
        
        planets.append(createPlanet(x: 100, y: 40, diameter: 330, imageName: "sun"))
        planets.append(createPlanet(x: 560, y: 70, diameter: 200, imageName: "moon"))
        planets.append(createPlanet(x: 40, y: 430, diameter: 280, imageName: "navyClouds"))
        planets.append(createPlanet(x: 460, y: 350, diameter: 340, imageName: "neptune"))
        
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
    
    
    // observer shopuld call this on fightCompleted
    
    @objc func gameComplete() {
        fightCompleted()
    }
    
    @objc func fightCompleted() {
        for (planetIndex, planetLabel) in planetLabels.enumerated(){
            let planet = gameState.planets[planetIndex]
            planetLabel.text = "\(planet.numberOfShips)"
            planetLabel.backgroundColor = gameState.players[planet.ownerPlayer].colour
        }
    }
    
    @objc func planetTapped(tapGestureRecognizer: UITapGestureRecognizer) {
        let tappedImage = tapGestureRecognizer.view as! UIImageView
        let tappedPlanetIndex = tappedImage.tag
        
        if(gameState.gameStage == .playerAttackingChoosingPlanetToAttackFrom) {
            planetTappedWhenInStageChoosingPlanetToAttack(tappedPlanetIndex)
        } else if(gameState.gameStage == .playerAssigningShips) {
            planetTappedWhenInStageChoosingPlanetToAssignShip(tappedPlanetIndex)
        } else {
            print("Waring image tapped but not handled in current game mode \(gameState.gameStage)")
        }
    }

    fileprivate func planetTappedWhenInStageChoosingPlanetToAttack(_ tappedPlanetIndex: Int) {
        if (gameState.currentPlayer == gameState.planets[tappedPlanetIndex].ownerPlayer) {
            let planetAttackingFromState = ["planetAttackFromIndex": tappedPlanetIndex]
            NotificationCenter.default.post(name: .planetToBeAttackingFromSelected,
                                            object: nil,
                                            userInfo: planetAttackingFromState)
            
            for (planetIndex, planetState) in gameState.planets.enumerated(){
               if (gameState.currentPlayer == planetState.ownerPlayer) {
                    planets[planetIndex].layer.borderColor = UIColor.red.cgColor
                    planets[planetIndex].layer.borderWidth = 15
                }else {
                    planets[planetIndex].layer.borderColor = UIColor.green.cgColor
                    planets[planetIndex].layer.borderWidth = 15
                }
            }
        } else if(gameState.gameStage == .playerAttackingChoosingPlanetToAttackFrom) {
            let planetAttackedToState = ["planetAttackedToIndex": tappedPlanetIndex]
            NotificationCenter.default.post(name: .planetGettingAttackedSelected,
                                            object: nil,
                                            userInfo: planetAttackedToState)
            
            for planetIndex in 0...planets.count - 1 {
                planets[planetIndex].layer.borderColor = UIColor.white.cgColor
                planets[planetIndex].layer.borderWidth = 5
            }
        }
    }

    fileprivate func planetTappedWhenInStageChoosingPlanetToAssignShip(_ tappedPlanetIndex: Int) {
        if (gameState.currentPlayer == gameState.planets[tappedPlanetIndex].ownerPlayer) {
//            let planetAttackingFromState = ["planetAttackFromIndex": tappedPlanetIndex]
//
//            for (planetIndex, planetState) in gameState.planets.enumerated(){
//               if (gameState.currentPlayer == planetState.ownerPlayer) {
//                    planets[planetIndex].layer.borderColor = UIColor.red.cgColor
//                    planets[planetIndex].layer.borderWidth = 15
//                }else {
//                    planets[planetIndex].layer.borderColor = UIColor.green.cgColor
//                    planets[planetIndex].layer.borderWidth = 15
//                }
//            }

            let planetAssignToState = ["planetAssigningShipIndex": tappedPlanetIndex]
            NotificationCenter.default.post(name: .planetAssigningShipSelected,
                                            object: nil,
                                            userInfo: planetAssignToState)

        } else  {
            print("planet pressed when assigning that current play does not own")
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


