//
//  localMultiplayer.swift
//  riskInSpace
//
//  Created by Tarun Avery on 19/07/2022.
//

import UIKit

class localMultiplayer: UIViewController {
    
    var gameState: GameState
    private var planets: [UIImageView] = []
    
    init(gameState: GameState) {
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
        
        NotificationCenter.default.addObserver(self, selector: #selector(currentPlayerAttack), name: Notification.Name("currentPlayerAttack"), object: nil)
        
    }
    
    @objc func currentPlayerAttack() {
        for (planetIndex, planetState) in gameState.planets.enumerated(){
            let owningPlayer = gameState.players[planetState.ownerPlayer]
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
            
            createPlanetLabel(planets[planetStateIndex], backgroundColor: owningPlayer.colour)
        }
    }
    
    fileprivate func createPlanetLabel(_ planet: UIImageView, backgroundColor: UIColor) {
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
    }
    
    
    
    fileprivate func createPlanets() {
        
        planets.append(createPlanet(x: 100, y: 40, diameter: 330, imageName: "sun"))
        planets.append(createPlanet(x: 560, y: 70, diameter: 200, imageName: "moon"))
        planets.append(createPlanet(x: 40, y: 430, diameter: 280, imageName: "navyClouds"))
        planets.append(createPlanet(x: 460, y: 350, diameter: 340, imageName: "neptune"))
        
        for planet in planets{
            let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(imageTapped(tapGestureRecognizer:)))
            planet.isUserInteractionEnabled = true
            planet.addGestureRecognizer(tapGestureRecognizer)
            
        }
    }
    
    
    // todo rename to planet tapped
    @objc func imageTapped(tapGestureRecognizer: UITapGestureRecognizer)
    {
        let tappedImage = tapGestureRecognizer.view as! UIImageView
        
        
        //        tappedImage.layer.borderWidth = 10
        NSLog("image tapped %s", tapGestureRecognizer)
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


