import XCTest
import XCUIAutomation

@MainActor
final class SafetyLimitsUITests: XCTestCase {
    func testPresetsSliderAndConfirmedOptOutSurviveRelaunch() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        openSafetyLimits(app)
        let slider = app.sliders["safetyLimitSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 5))
        XCTAssertTrue(slider.isEnabled)
        let initialValue = slider.value as? String
        slider.adjust(toNormalizedSliderPosition: 0.5)
        XCTAssertNotEqual(slider.value as? String, initialValue)

        revealButton("newAccountSafetyPreset", in: app).tap()
        scrollToTop(app)
        XCTAssertTrue((slider.value as? String)?.contains("25") == true)
        revealButton("establishedAccountSafetyPreset", in: app).tap()
        scrollToTop(app)
        XCTAssertTrue((slider.value as? String)?.contains("100") == true)

        let toggle = app.switches["safetyLimitsToggle"]
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.94, dy: 0.5)).tap()
        let warning = app.alerts["Turn Off Safety Limits?"]
        XCTAssertTrue(warning.waitForExistence(timeout: 5))
        XCTAssertTrue(warning.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", "restrictions")
        ).firstMatch.exists)
        warning.buttons["Keep Safety Limits On"].tap()
        XCTAssertEqual(toggle.value as? String, "1")
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.94, dy: 0.5)).tap()
        XCTAssertTrue(warning.waitForExistence(timeout: 5))
        warning.buttons["Turn Off Safety Limits"].tap()
        XCTAssertEqual(toggle.value as? String, "0")

        app.terminate()
        app.launch()
        openSafetyLimits(app)
        XCTAssertTrue(slider.waitForExistence(timeout: 5))
        XCTAssertFalse(slider.isEnabled)
        XCTAssertTrue((slider.value as? String)?.contains("100") == true)
        revealButton("safetyGuidelinesLink", in: app).tap()
        XCTAssertTrue(app.navigationBars["Safety Guidelines"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Protect Your Instagram Account"].exists)
        let finalAdvice = app.staticTexts["No configuration guarantees protection against account restrictions, regardless of account age."]
        for _ in 0..<10 {
            if finalAdvice.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(finalAdvice.isHittable)
        for title in ["Instagram Community Standards", "Instagram Terms of Use", "Instagram Account Status"] {
            let resource = app.links[title].exists ? app.links[title] : app.buttons[title]
            for _ in 0..<6 {
                if resource.isHittable { break }
                app.swipeUp()
            }
            XCTAssertTrue(resource.exists && resource.isHittable, title)
            XCTAssertTrue(resource.isEnabled, title)
        }
        app.navigationBars["Safety Guidelines"].buttons["Safety Limits"].tap()
        scrollToTop(app)
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.94, dy: 0.5)).tap()
        scrollToTop(app)
        XCTAssertTrue(slider.isEnabled)
    }

    private func openSafetyLimits(_ app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts["Your Instagram review space"].waitForExistence(timeout: 15))
        let menu = app.tabBars.buttons["Menu"].exists
            ? app.tabBars.buttons["Menu"] : app.buttons["Menu"].firstMatch
        menu.tap()
        revealButton("safetyLimitsMenu", in: app).tap()
        XCTAssertTrue(app.navigationBars["Safety Limits"].waitForExistence(timeout: 5))
    }

    private func revealButton(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        let button = app.buttons[identifier]
        for _ in 0..<8 {
            if button.exists && button.isHittable { return button }
            app.swipeUp()
        }
        XCTAssertTrue(button.exists && button.isHittable, "Missing button: " + identifier)
        return button
    }

    private func scrollToTop(_ app: XCUIApplication) {
        for _ in 0..<6 { app.swipeDown() }
    }
}
