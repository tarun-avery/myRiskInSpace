//
//  riskInSpaceUITests.swift
//  riskInSpaceUITests
//
//  Created by Tarun Avery on 18/07/2022.
//

import XCTest

class riskInSpaceUITests: XCTestCase {

    func testExample() throws {
        let app = XCUIApplication()
        app.launch()

        let newGameButton = app/*@START_MENU_TOKEN@*/.staticTexts["New Game"]/*[[".buttons[\"New Game\"].staticTexts[\"New Game\"]",".staticTexts[\"New Game\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        XCTAssertTrue(newGameButton.exists)
        newGameButton.tap()
        
        let singlePlayerButton = app/*@START_MENU_TOKEN@*/.staticTexts["Single Player"]/*[[".buttons[\"Single Player\"].staticTexts[\"Single Player\"]",".staticTexts[\"Single Player\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        XCTAssertTrue(singlePlayerButton.exists)
        singlePlayerButton.tap()
        
        let backButton = app.navigationBars["UIView"].buttons["Back"]
        backButton.tap()

        let localMultiplayerButton = app/*@START_MENU_TOKEN@*/.staticTexts["Local Multiplayer"]/*[[".buttons[\"Local Multiplayer\"].staticTexts[\"Local Multiplayer\"]",".staticTexts[\"Local Multiplayer\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        XCTAssertTrue(localMultiplayerButton.exists)
        localMultiplayerButton.tap()
        backButton.tap()
        
        let backToMainMenuButton = app/*@START_MENU_TOKEN@*/.staticTexts["Back to Main Menu"]/*[[".buttons[\"Back to Main Menu\"].staticTexts[\"Back to Main Menu\"]",".staticTexts[\"Back to Main Menu\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        XCTAssertTrue(backToMainMenuButton.exists)
        backToMainMenuButton.tap()
        
    }
    
}
