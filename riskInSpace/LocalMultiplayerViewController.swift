//
//  localMultiplayer.swift
//  riskInSpace
//
//  Created by Tarun Avery on 19/07/2022.
//

import UIKit

class LocalMultiplayerViewController: UIViewController {
    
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
        
        assigningSpaceships()
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(currentPlayerAttack),
                                               name: Notification.Name("currentPlayerAttack"),
                                               object: nil)
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(fightCompleted),
                                               name: Notification.Name("fightCompleted"),
                                               object: nil)

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(gameComplete),
                                               name: Notification.Name("gameComplete"),
                                               object: nil)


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
    
    fileprivate func assigningSpaceships() {
        for (planetStateIndex, planetState) in gameState.planets.enumerated(){
            let owningPlayer = gameState.players[planetState.ownerPlayer]
            
            let planetLabel = createPlanetLabel(planets[planetStateIndex], backgroundColor: owningPlayer.colour)

            planetLabels.append(planetLabel)

        }
    }
    
    fileprivate func createPlanetLabel(_ planet: UIImageView, backgroundColor: UIColor) -> UILabel{
        let height = 50.0
        let width = 50.0
        let frame = CGRect(x: planet.frame.midX - width / 2.0, y: planet.frame.midY - height / 2.0, width: width, height: height)
        let planetLabel = UILabel(frame: frame)
        planetLabel.text = "3"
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
            let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(imageTapped(tapGestureRecognizer:)))
            planet.isUserInteractionEnabled = true
            planet.tag = planetIndex
            planet.addGestureRecognizer(tapGestureRecognizer)
            
        }
    }

    
    // observer shopuld call this on fightCompleted

    @objc func gameComplete() {
        fightCompleted()
    }

    @objc func fightCompleted() {
        for (planetIndex, planetLabel) in planetLabels.enumerated(){
            print("\(planetIndex) updating ships to \(gameState.planets[planetIndex].numberOfShips)")

            let planet = gameState.planets[planetIndex]
            planetLabel.text = "\(planet.numberOfShips)"
            planetLabel.backgroundColor = gameState.players[planet.ownerPlayer].colour
            
        }

    }
    
    @objc func imageTapped(tapGestureRecognizer: UITapGestureRecognizer) {
        let tappedImage = tapGestureRecognizer.view as! UIImageView
        let tappedPlanetIndex = tappedImage.tag
        
        
        //        todo how do we know that we're attacking
        
        NSLog("you selected planet %d", tappedImage.tag)
        
        if(gameState.gameStage == .playerAttackingChoosingPlanetToAttackFrom) {
            if (gameState.currentPlayer == gameState.planets[tappedPlanetIndex].ownerPlayer) {
                let planetAttackingFromState = ["planetAttackFromIndex": tappedImage.tag]
                NSLog("you selected planet %d that you own", tappedImage.tag)
                NotificationCenter.default.post(name: NSNotification.Name("planetToBeAttackingFromSelected"),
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
                
//                gameState.gameStage =
            } else if(gameState.gameStage == .playerAttackingChoosingPlanetToAttackFrom) {
                let planetAttackedToState = ["planetAttackedToIndex": tappedImage.tag]
                NSLog("you selected the planet %d you want to attack", tappedImage.tag)
                NotificationCenter.default.post(name: NSNotification.Name("planetGettingAttackedSelected"),
                                                object: nil,
                                                userInfo: planetAttackedToState)
                
                for (planetIndex, planetState) in gameState.planets.enumerated(){
                        planets[planetIndex].layer.borderColor = UIColor.white.cgColor
                        planets[planetIndex].layer.borderWidth = 5
                    }
        

        }

        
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


