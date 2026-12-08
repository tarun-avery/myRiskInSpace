import XCTest

final class RiskInSpaceUITests: XCTestCase {
  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  func testLocalMatchCanDeployAttackAndResumeAfterRelaunch() {
    let app = XCUIApplication()
    app.launchArguments = ["-testSaveSlot", UUID().uuidString]
    app.launch()

    app.buttons["New Game"].tap()
    app.buttons["Local Multiplayer"].tap()
    app.buttons["3 players"].tap()
    XCTAssertTrue(app.staticTexts["Claim sectors"].waitForExistence(timeout: 5))

    app.buttons["Quick Setup"].tap()
    app.alerts.buttons["Complete Setup"].tap()
    XCTAssertTrue(app.staticTexts["Reinforce"].waitForExistence(timeout: 5))
    let screenshot = XCTAttachment(screenshot: app.screenshot())
    screenshot.name = "Star map during reinforcement"
    screenshot.lifetime = .keepAlways
    add(screenshot)

    let board = app.scrollViews["star-map"]
    let availableSectors = board.buttons.matching(
      NSPredicate(format: "identifier BEGINSWITH 'sector-' AND enabled == true"))
    let sector = visibleSector(in: availableSectors, board: board)
    sector.tap()
    let deployAll = app.buttons["Deploy All"]
    XCTAssertTrue(deployAll.waitForExistence(timeout: 5))
    deployAll.tap()

    XCTAssertTrue(app.staticTexts["Attack"].waitForExistence(timeout: 5))
    let source = visibleSector(in: availableSectors, board: board)
    let sourceIdentifier = source.identifier
    source.tap()
    let target = visibleSector(
      in: availableSectors.matching(
        NSPredicate(format: "identifier != %@", sourceIdentifier)
      ), board: board)
    target.tap()
    if app.buttons["3 dice"].exists {
      app.buttons["3 dice"].tap()
    } else if app.buttons["2 dice"].exists {
      app.buttons["2 dice"].tap()
    }
    if app.buttons["Defend with 2 dice"].exists {
      app.buttons["Defend with 2 dice"].tap()
    } else {
      app.buttons["Defend with 1 die"].tap()
    }
    XCTAssertTrue(app.staticTexts["battle-result"].waitForExistence(timeout: 5))

    app.terminate()
    app.launch()
    app.buttons["Continue Game"].tap()
    XCTAssertTrue(app.staticTexts["battle-result"].waitForExistence(timeout: 5))
    let confirm = app.buttons["Confirm Capture"]
    let keepMinimum = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Keep '"))
      .firstMatch
    if confirm.exists {
      confirm.tap()
    } else if keepMinimum.exists {
      keepMinimum.tap()
    }
    app.buttons["Finish Attacks"].tap()
    app.buttons["End Turn"].tap()
    XCTAssertTrue(app.staticTexts["Pass the device"].waitForExistence(timeout: 5))
    app.buttons["Ready"].tap()
    XCTAssertTrue(app.staticTexts["Reinforce"].exists)
  }

  func testSinglePlayerCompletesSetupAndProvidesRules() {
    let app = XCUIApplication()
    app.launchArguments = ["-testSaveSlot", UUID().uuidString]
    app.launch()

    app.buttons["New Game"].tap()
    app.buttons["Single Player"].tap()
    let humanFleet = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'You '"))
      .firstMatch
    XCTAssertTrue(humanFleet.waitForExistence(timeout: 8))
    let board = app.scrollViews["star-map"]
    let available = board.buttons.matching(
      NSPredicate(format: "identifier BEGINSWITH 'sector-' AND enabled == true")
    )
    let ownedSector = visibleSector(in: available, board: board)
    ownedSector.tap()
    ownedSector.tap()
    XCTAssertTrue(app.staticTexts["Place a neutral ship"].waitForExistence(timeout: 5))
    visibleSector(in: available, board: board).tap()
    let lowerReserve = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Reserve: 24'"))
      .firstMatch
    XCTAssertTrue(lowerReserve.waitForExistence(timeout: 8))
    XCTAssertTrue(humanFleet.exists)
    app.buttons["Quick Setup"].tap()
    app.alerts.buttons["Complete Setup"].tap()
    let activeTurn = app.staticTexts.matching(
      NSPredicate(
        format: "label IN %@", ["Reinforce", "Attack", "Defend", "Fortify", "Secure your capture"])
    )
    XCTAssertTrue(activeTurn.firstMatch.waitForExistence(timeout: 12))
    app.buttons["Rules"].tap()
    XCTAssertTrue(app.staticTexts["How to play"].waitForExistence(timeout: 5))
    app.buttons["Done"].tap()
    XCTAssertTrue(app.scrollViews["star-map"].exists)
  }

  private func visibleSector(in buttons: XCUIElementQuery, board: XCUIElement) -> XCUIElement {
    board.swipeDown()
    board.swipeDown()
    for _ in 0..<5 {
      if let hit = buttons.allElementsBoundByIndex.first(where: { $0.isHittable }) {
        return board.buttons[hit.identifier]
      }
      board.swipeUp()
    }
    XCTFail("Expected a selectable sector on the star map")
    return buttons.firstMatch
  }
}
