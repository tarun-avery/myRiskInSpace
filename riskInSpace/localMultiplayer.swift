//
//  localMultiplayer.swift
//  riskInSpace
//
//  Created by Tarun Avery on 19/07/2022.
//

import UIKit

class localMultiplayer: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let planets = createPlanets()

        assigningSpaceships(planets)
        
    }
    
    fileprivate func assigningSpaceships(_ planets: [UIImageView]) {
        for (planetIndex, planet) in planets.enumerated(){
            if (planetIndex % 2 == 0) {
                createPlanetLabel(planet, backgroundColor: .orange)
            }else{
                createPlanetLabel(planet, backgroundColor: .blue)
                
            }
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
        //        planetLabel.layer.cornerRadius = planetLabel.frame.size.width / 2
        planetLabel.textAlignment = .center
        planetLabel.layer.borderWidth = 5
        planetLabel.layer.borderColor = UIColor.white.cgColor
        view.addSubview(planetLabel)
    }
    
    
    
    fileprivate func createPlanets() -> Array<UIImageView> {
        var planets: [UIImageView] = []
        
        planets.append(createPlanet(x: 90, y: 200, diameter: 330, imageName: "sun"))
        planets.append(createPlanet(x: 530, y: 390, diameter: 200, imageName: "moon"))
        planets.append(createPlanet(x: 100, y: 690, diameter: 200, imageName: "navyClouds"))
        planets.append(createPlanet(x: 410, y: 740, diameter: 400, imageName: "neptune"))
        
        for planet in planets{
            let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(imageTapped(tapGestureRecognizer:)))
            planet.isUserInteractionEnabled = true
            planet.addGestureRecognizer(tapGestureRecognizer)
            
        }
        return planets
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


