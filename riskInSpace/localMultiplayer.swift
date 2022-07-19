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
        let planetImageView1 = createPlanet(x: 90, y: 200, diameter: 330, imageName: "sun")
        let planetImageView2 = createPlanet(x: 530, y: 390, diameter: 200, imageName: "moon")
        let planetImageView3 = createPlanet(x: 100, y: 690, diameter: 200, imageName: "navyClouds")
        let planetImageView4 = createPlanet(x: 410, y: 740, diameter: 400, imageName: "neptune")
        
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


