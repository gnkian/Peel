import XCTest
import XCUIAutomation

@MainActor
final class PeelUITests: XCTestCase {
    func testNavigationAndCaptureBaseline() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        let review = app.staticTexts["Your Instagram review space"]
        XCTAssertTrue(review.waitForExistence(timeout: 15))
        capture("Review", app: app)

        for title in ["Unfollowers", "Followers", "Mutual", "Menu", "Review"] {
            let tab = app.tabBars.buttons[title]
            if tab.exists {
                tab.tap()
            } else {
                let sidebarButton = app.buttons[title].firstMatch
                XCTAssertTrue(sidebarButton.waitForExistence(timeout: 5), "Missing navigation: " + title)
                sidebarButton.tap()
            }
            if title == "Review" {
                XCTAssertTrue(review.waitForExistence(timeout: 5))
            } else {
                XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 5))
            }
            capture(title, app: app)
        }
    }

    func testCorruptStorageShowsRecoveryAndRetry() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launchEnvironment["PEEL_UI_TEST_CORRUPT_STORE"] = "1"
        app.launch()
        let alert = app.alerts["Operation Could Not Complete"]
        XCTAssertTrue(alert.waitForExistence(timeout: 15))
        XCTAssertTrue(alert.buttons["Retry"].exists)
        XCTAssertTrue(alert.buttons["Restore Backup"].exists)
        capture("Corrupt storage recovery", app: app)
        alert.buttons["Retry"].tap()
        XCTAssertTrue(alert.waitForExistence(timeout: 15))
        alert.buttons["Restore Backup"].tap()
        let cancelPicker = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancelPicker.waitForExistence(timeout: 10))
        cancelPicker.tap()
        XCTAssertTrue(app.staticTexts["Your Instagram review space"].waitForExistence(timeout: 5))
    }

    func testDashboardLargeTextAndRotation() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        defer { XCUIDevice.shared.orientation = .portrait }
        XCTAssertTrue(app.images["peelLogo"].waitForExistence(timeout: 15))
        for orientation in [UIDeviceOrientation.portrait, .landscapeLeft] {
            XCUIDevice.shared.orientation = orientation
            let progress = app.otherElements["reviewProgress"]
            XCTAssertTrue(progress.waitForExistence(timeout: 5))
            for _ in 0..<6 {
                let bottom = app.tabBars.firstMatch.exists ? app.tabBars.firstMatch.frame.minY : app.frame.maxY
                if progress.frame.minY >= app.frame.minY && progress.frame.maxY <= bottom { break }
                let content = app.scrollViews["dashboardScroll"]
                if progress.frame.minY < app.frame.minY { content.swipeDown() } else { content.swipeUp() }
            }
            XCTAssertGreaterThanOrEqual(progress.frame.minY, app.frame.minY)
            XCTAssertLessThanOrEqual(progress.frame.maxY, app.frame.maxY)
            capture("Large text dashboard \(orientation.rawValue)", app: app)
            // Informational progress remains exposed even with login-dependent actions disabled.
            XCTAssertTrue(app.staticTexts["Progress"].exists)
            XCTAssertFalse(app.buttons["importLists"].isEnabled)
            if !app.tabBars.firstMatch.exists {
                XCTAssertLessThanOrEqual(app.buttons["Unfollowers"].firstMatch.frame.height, 160,
                                         "Sidebar labels must not break into many word fragments.")
            }
        }
    }

    func testVersionFiveTapsAndPopulatedLists() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        XCTAssertTrue(app.images["peelLogo"].waitForExistence(timeout: 15))
        app.images["peelLogo"].press(forDuration: 1)
        loadDemoAccounts(app)
        XCTAssertFalse(app.buttons["Exit Demo"].exists)
        selectTab("Unfollowers", in: app)
        XCTAssertTrue(app.navigationBars["Unfollowers"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Mass Unfollow"].exists)
        let openAccount = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Unfollow @")).firstMatch
        XCTAssertTrue(openAccount.exists)
        XCTAssertGreaterThanOrEqual(openAccount.frame.height, 44 - 0.001)
        XCTAssertLessThanOrEqual(openAccount.frame.height, 48)
        capture("Imported sample accounts in the normal workspace", app: app)
    }


    func testSampleArchiveReviewAndImportedRelationships() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        loadDemoAccounts(app)
        selectTab("Mutual", in: app)
        XCTAssertTrue(app.staticTexts["0 of 20 reviewed"].waitForExistence(timeout: 10))
        let search = app.textFields["usernameSearch"]
        search.tap()
        search.typeText("corsair")
        XCTAssertTrue(app.staticTexts["@corsair"].waitForExistence(timeout: 5))
        app.buttons["cancelUsernameSearch"].tap()
        selectTab("Review", in: app)
        XCTAssertTrue(app.buttons["Login to Instagram"].exists)
        XCTAssertFalse(app.buttons["importLists"].isEnabled)
        XCTAssertFalse(app.buttons["Exit Demo"].exists)
        capture("Sample relationships without confirmed login", app: app)
    }


    func testSampleListsPersistWithoutASeparateRetentionFlow() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        loadDemoAccounts(app)
        XCTAssertTrue(app.buttons["Login to Instagram"].exists)
        XCTAssertTrue(app.staticTexts["60"].firstMatch.exists)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.images["peelLogo"].waitForExistence(timeout: 15))
        XCTAssertTrue(app.staticTexts["60"].firstMatch.exists)
        XCTAssertTrue(app.buttons["Login to Instagram"].exists)
        selectTab("Menu", in: app)
        XCTAssertFalse(app.buttons["debugMenu"].exists)
    }


    func testSampleReplacementConfirmationAndRestrictedProfileActions() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        loadDemoAccounts(app)
        selectTab("Mutual", in: app)
        let actions = app.buttons["Actions for @corsair"]
        reveal(actions, in: app)
        actions.tap()
        app.buttons["Exclude Account"].tap()
        XCTAssertFalse(app.staticTexts["@corsair"].exists)
        selectTab("Menu", in: app)
        reveal(app.buttons["loadDemoAccounts"], in: app)
        app.buttons["loadDemoAccounts"].tap()
        let replacement = app.alerts["Replace Saved Lists?"]
        XCTAssertTrue(replacement.waitForExistence(timeout: 5))
        XCTAssertTrue(replacement.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Export a backup")).firstMatch.exists)
        replacement.buttons["Cancel"].tap()
        selectTab("Mutual", in: app)
        XCTAssertFalse(app.staticTexts["@corsair"].exists)
        selectTab("Menu", in: app)
        app.buttons["loadDemoAccounts"].tap()
        XCTAssertTrue(replacement.waitForExistence(timeout: 5))
        replacement.buttons["I Have Backed Up"].tap()
        selectTab("Mutual", in: app)
        XCTAssertTrue(app.staticTexts["@corsair"].waitForExistence(timeout: 10))
        selectTab("Review", in: app)
        XCTAssertTrue(app.buttons["Login to Instagram"].exists)
    }


    func testDebugUpdatePreviewAndHardReset() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        loadDemoAccounts(app)
        selectTab("Menu", in: app)
        reveal(app.buttons["loadDemoAccounts"], in: app)
        app.buttons["fakeUpdate"].tap()
        XCTAssertTrue(app.buttons["downloadUpdate"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["updateChangelog"].exists)
        app.buttons["downloadUpdate"].tap()
        let preview = app.alerts["Demo Update"]
        XCTAssertTrue(preview.waitForExistence(timeout: 5))
        preview.buttons["OK"].tap()
        app.buttons["Close update"].tap()
        app.buttons["hardReset"].tap()
        let reset = app.alerts["Hard Reset Peel?"]
        XCTAssertTrue(reset.waitForExistence(timeout: 5))
        reset.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["fakeUpdate"].exists)
        app.buttons["hardReset"].tap()
        reset.buttons["Hard Reset"].tap()
        XCTAssertTrue(app.buttons["Login to Instagram"].waitForExistence(timeout: 15))
        XCTAssertFalse(app.staticTexts["60"].exists)
        selectTab("Menu", in: app)
        XCTAssertFalse(app.buttons["debugMenu"].exists)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["Login to Instagram"].waitForExistence(timeout: 15))
        XCTAssertFalse(app.staticTexts["60"].exists)
    }


    func testDocumentPickerCancellationAndRepeat() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        // Simulate the existing user-confirmed login flag without opening Instagram.
        app.launchArguments += ["-peel-instagram-login-confirmed", "YES"]
        app.launch()
        let archive = app.buttons["importLists"]
        XCTAssertTrue(archive.waitForExistence(timeout: 15))
        XCTAssertTrue(archive.isEnabled)
        for _ in 0..<2 {
            archive.tap()
            let cancel = app.buttons["Cancel"].firstMatch
            XCTAssertTrue(cancel.waitForExistence(timeout: 10))
            cancel.tap()
            XCTAssertTrue(archive.waitForExistence(timeout: 5))
            XCTAssertTrue(archive.isHittable)
            XCTAssertFalse(app.alerts["Operation Could Not Complete"].exists)
        }

        let menu = app.tabBars.buttons["Menu"].exists ? app.tabBars.buttons["Menu"] : app.buttons["Menu"].firstMatch
        menu.tap()
        app.buttons["backupMenu"].tap()
        let restore = app.buttons["Restore Progress"]
        for _ in 0..<2 {
            XCTAssertTrue(restore.waitForExistence(timeout: 5))
            restore.tap()
            let cancel = app.buttons["Cancel"].firstMatch
            XCTAssertTrue(cancel.waitForExistence(timeout: 10))
            cancel.tap()
            XCTAssertTrue(restore.waitForExistence(timeout: 5))
            XCTAssertTrue(restore.isHittable)
            XCTAssertFalse(app.alerts["Operation Could Not Complete"].exists)
            XCTAssertFalse(app.staticTexts["Working…"].exists)
        }
    }

    func testPrivacyInformationNavigation() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        let menu = app.tabBars.buttons["Menu"].exists ? app.tabBars.buttons["Menu"] : app.buttons["Menu"].firstMatch
        XCTAssertTrue(menu.waitForExistence(timeout: 15))
        menu.tap()
        let privacy = app.buttons["Privacy & Storage"].firstMatch
        XCTAssertTrue(privacy.waitForExistence(timeout: 5))
        privacy.tap()
        XCTAssertTrue(app.navigationBars["Privacy & Storage"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Instagram website sessions"].exists)
        capture("Privacy and storage explanation", app: app)
    }

    func testBackupShareCancellationAndRepeat() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        let menu = app.tabBars.buttons["Menu"].exists ? app.tabBars.buttons["Menu"] : app.buttons["Menu"].firstMatch
        XCTAssertTrue(menu.waitForExistence(timeout: 15))
        menu.tap()
        XCTAssertFalse(app.buttons["Save Progress"].exists)
        XCTAssertFalse(app.buttons["Restore Progress"].exists)
        app.buttons["backupMenu"].tap()
        XCTAssertTrue(app.navigationBars["Backup"].waitForExistence(timeout: 5))

        for _ in 0..<2 {
            let save = app.buttons["Save Progress"]
            XCTAssertTrue(save.waitForExistence(timeout: 5))
            save.tap()
            let export = app.buttons["Export JSON Backup"]
            XCTAssertTrue(export.waitForExistence(timeout: 5))
            export.tap()

            // UIKit may present a popover on iPhone as well as iPad.
            // Select cancellation from the actual presentation, not the device idiom.
            let popover = app.popovers.firstMatch
            let close = app.buttons["Close"]
            let presented = XCTNSPredicateExpectation(
                predicate: NSPredicate { _, _ in popover.exists || close.exists }, object: app
            )
            XCTAssertEqual(XCTWaiter.wait(for: [presented], timeout: 5), .completed)
            if popover.exists {
                let outside = CGPoint(x: app.frame.minX + 8, y: app.frame.midY)
                XCTAssertFalse(popover.frame.contains(outside), "Cancellation must tap outside the actual popover.")
                app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
                    .withOffset(CGVector(dx: outside.x - app.frame.minX, dy: outside.y - app.frame.minY)).tap()
                let dismissed = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
                    !app.popovers.firstMatch.exists
                }, object: app)
                XCTAssertEqual(XCTWaiter.wait(for: [dismissed], timeout: 5), .completed)
            } else {
                XCTAssertTrue(close.exists)
                close.tap()
                let dismissed = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
                    !app.buttons["Close"].exists
                }, object: app)
                XCTAssertEqual(XCTWaiter.wait(for: [dismissed], timeout: 5), .completed)
            }
            // Keep the original disappearance requirements above, querying afresh
            // after dismissal, and also verify restored interaction and reopening.
            let resumed = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in save.isHittable }, object: app)
            XCTAssertEqual(XCTWaiter.wait(for: [resumed], timeout: 5), .completed)
            XCTAssertTrue(save.isHittable, "Cancellation must restore the Menu for the next export.")
            save.tap()
            XCTAssertTrue(export.waitForExistence(timeout: 5), "Cancellation must allow another export.")
            XCTAssertTrue(export.isHittable)
            app.buttons["Done"].tap()
            XCTAssertTrue(save.waitForExistence(timeout: 5))
        }
        capture("Repeated fictional backup cancellation", app: app)
    }

    func testExclusionsAndNumberColumnStayConsistentAcrossTabs() {
        verifyExclusionsAndNumberColumn(contentSize: nil)
    }

    func testAccountRowsAtAccessibilityTextSize() {
        verifyExclusionsAndNumberColumn(contentSize: "UICTContentSizeCategoryAccessibilityXXXL")
    }

    private func verifyExclusionsAndNumberColumn(contentSize: String?) {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        if let contentSize { app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize] }
        app.launch()
        XCTAssertTrue(app.images["peelLogo"].waitForExistence(timeout: 15))
        loadDemoAccounts(app)
        func select(_ title: String) {
            let tab = app.tabBars.buttons[title]
            (tab.exists ? tab : app.buttons[title].firstMatch).tap()
        }
        func reveal(_ element: XCUIElement) {
            for _ in 0..<12 {
                if element.exists && element.isHittable { return }
                app.scrollViews.firstMatch.swipeUp()
            }
            XCTAssertTrue(element.exists && element.isHittable)
        }
        var previousUsernameX: CGFloat?
        for (title, user) in [("Unfollowers", "adobe"),
                              ("Followers", "fujifilmx_us"),
                              ("Mutual", "corsair")] {
            select(title)
            let actions = app.buttons["Actions for @" + user]
            reveal(actions)
            let usernameX = app.staticTexts["@" + user].frame.minX
            if let previousUsernameX { XCTAssertEqual(usernameX, previousUsernameX, accuracy: 0.5) }
            previousUsernameX = usernameX
            actions.tap()
            app.buttons["Exclude Account"].tap()
            XCTAssertFalse(app.staticTexts["@" + user].exists)
            let filter = app.buttons["accountFilter"]
            for _ in 0..<8 {
                if filter.exists && filter.isHittable { break }
                app.scrollViews.firstMatch.swipeDown()
            }
            filter.tap()
            app.buttons["Excluded"].tap()
            reveal(app.staticTexts["@" + user])
            XCTAssertTrue(app.staticTexts["@" + user].exists)
            capture("Excluded account recoverable in " + title, app: app)
        }
        select("Unfollowers")
        let filter = app.buttons["accountFilter"]
        for _ in 0..<8 {
            if filter.exists && filter.isHittable { break }
            app.scrollViews.firstMatch.swipeDown()
        }
        filter.tap()
        app.buttons["All"].tap()
        let first = app.staticTexts["@apple"]
        reveal(first)
        let firstX = first.frame.minX
        let tenth = app.staticTexts["@figma"]
        reveal(tenth)
        XCTAssertEqual(tenth.frame.minX, firstX, accuracy: 0.5)
        capture("Aligned one and two digit account numbers", app: app)
    }

    func testPhotoCacheClearRequiresConfirmationAndCanBeCancelled() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        XCTAssertTrue(app.images["peelLogo"].waitForExistence(timeout: 15))
        let menu = app.tabBars.buttons["Menu"].exists ? app.tabBars.buttons["Menu"] : app.buttons["Menu"].firstMatch
        menu.tap()
        XCTAssertFalse(app.buttons["Reset Lists"].exists)
        app.buttons["Reset Data"].tap()
        XCTAssertTrue(app.navigationBars["Reset Data"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Reset Lists"].exists)
        let session = app.buttons["instagramSessionAction"]
        XCTAssertEqual(session.label, "Login to Instagram")
        XCTAssertTrue(session.isEnabled)
        XCTAssertGreaterThan(session.frame.minY, app.buttons["clearPhotoCache"].frame.minY)
        let cache = app.buttons["clearPhotoCache"]
        for _ in 0..<5 {
            if cache.exists && cache.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(cache.waitForExistence(timeout: 10))
        let calculated = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: app.staticTexts["Calculating…"])
        XCTAssertEqual(XCTWaiter.wait(for: [calculated], timeout: 10), .completed)
        let initialLabel = cache.label
        cache.tap()
        let explanation = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Clearing the cache will require Peel")).firstMatch
        XCTAssertTrue(explanation.waitForExistence(timeout: 5))
        XCTAssertEqual(explanation.label, "Clearing the cache will require Peel to reindex the profile photo library.")
        app.buttons["Cancel"].tap()
        XCTAssertFalse(explanation.exists)
        XCTAssertEqual(cache.label, initialLabel)
        cache.tap()
        XCTAssertTrue(explanation.waitForExistence(timeout: 5))
        app.buttons["Clear Cache"].tap()
        XCTAssertFalse(explanation.exists)
        XCTAssertTrue(cache.waitForExistence(timeout: 5))
        XCTAssertFalse(app.alerts["Could Not Update Photo Cache"].exists)
        capture("Photo cache cleared after confirmation", app: app)
    }

    func testLogoutBecomesWorkingLoginAfterSigningOut() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launchArguments += ["-peel-instagram-login-confirmed", "YES"]
        app.launch()
        XCTAssertTrue(app.images["peelLogo"].waitForExistence(timeout: 15))
        func verifyListMessage(_ expected: String, absent: String) {
            for title in ["Unfollowers", "Followers", "Mutual"] {
                let tab = app.tabBars.buttons[title].exists ? app.tabBars.buttons[title] : app.buttons[title].firstMatch
                tab.tap()
                XCTAssertTrue(app.staticTexts[expected].waitForExistence(timeout: 5), title)
                XCTAssertFalse(app.staticTexts[absent].exists, title)
            }
        }
        let loggedOutMessage = "Please login to instagram first to manage your lists."
        let comparisonMessage = "Your accounts will appear here after comparing lists."
        verifyListMessage(comparisonMessage, absent: loggedOutMessage)
        let menu = app.tabBars.buttons["Menu"].exists ? app.tabBars.buttons["Menu"] : app.buttons["Menu"].firstMatch
        menu.tap()
        app.buttons["Reset Data"].tap()
        let logout = app.buttons["instagramSessionAction"]
        XCTAssertTrue(logout.waitForExistence(timeout: 5))
        XCTAssertTrue(logout.isEnabled)
        logout.tap()
        let confirmation = app.alerts["Log out of Instagram?"]
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        XCTAssertTrue(confirmation.buttons["Log Out"].exists)
        confirmation.buttons["Cancel"].tap()
        XCTAssertEqual(logout.label, "Log Out of Instagram")
        XCTAssertTrue(logout.isEnabled)
        logout.tap()
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        confirmation.buttons["Log Out"].tap()
        let login = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == true AND enabled == true AND label == %@", "Login to Instagram"), object: logout)
        XCTAssertEqual(XCTWaiter.wait(for: [login], timeout: 15), .completed)
        XCTAssertEqual(logout.label, "Login to Instagram")
        XCTAssertGreaterThan(logout.frame.minY, app.buttons["clearPhotoCache"].frame.minY)
        logout.tap()
        XCTAssertTrue(app.navigationBars["Sign in to Instagram"].waitForExistence(timeout: 10))
        app.buttons["Close"].tap()
        XCTAssertTrue(app.navigationBars["Reset Data"].waitForExistence(timeout: 5))
        XCTAssertEqual(logout.label, "Login to Instagram")
        verifyListMessage(loggedOutMessage, absent: comparisonMessage)
        capture("Login available after signing out", app: app)
    }

    func testResetDataLoginUsesTheReviewLoginGuideAndCanBeClosed() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        let reviewLogin = app.buttons["Login to Instagram"]
        XCTAssertTrue(reviewLogin.waitForExistence(timeout: 15))
        reviewLogin.tap()
        XCTAssertTrue(app.navigationBars["Sign in to Instagram"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Login complete"].exists)
        app.buttons["Close"].tap()
        let menu = app.tabBars.buttons["Menu"].exists ? app.tabBars.buttons["Menu"] : app.buttons["Menu"].firstMatch
        menu.tap()
        app.buttons["Reset Data"].tap()
        let session = app.buttons["instagramSessionAction"]
        XCTAssertEqual(session.label, "Login to Instagram")
        XCTAssertTrue(session.isEnabled)
        session.tap()
        XCTAssertTrue(app.navigationBars["Sign in to Instagram"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Login complete"].exists)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.navigationBars["Reset Data"].waitForExistence(timeout: 5))
        XCTAssertEqual(session.label, "Login to Instagram")
    }

    func testSearchCancelAcrossTabs() throws {
        try verifySearchAcrossTabs(checkDragging: false)
    }

    func testKeyboardDraggingAcrossTabs() throws {
        try verifySearchAcrossTabs(checkDragging: true)
    }

    private func verifySearchAcrossTabs(checkDragging: Bool) throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        XCTAssertTrue(app.images["peelLogo"].waitForExistence(timeout: 15))
        loadDemoAccounts(app)
        let keyboardHidden = NSPredicate { _, _ in
            let keyboard = app.keyboards.firstMatch
            return !keyboard.exists || !keyboard.frame.intersects(app.frame)
        }
        for title in ["Unfollowers", "Followers", "Mutual"] {
            let tab = app.tabBars.buttons[title]
            (tab.exists ? tab : app.buttons[title].firstMatch).tap()
            let field = app.textFields["usernameSearch"]
            for _ in 0..<6 {
                if field.exists && field.isHittable { break }
                app.swipeUp()
            }
            XCTAssertTrue(field.waitForExistence(timeout: 5), title)
            field.tap()
            field.typeText(checkDragging ? "a" : "zzzz_peel_no_match")
            let cancel = app.buttons["cancelUsernameSearch"]
            XCTAssertTrue(cancel.exists, title)
            if checkDragging {
                let keyboardVisible = NSPredicate { _, _ in
                    let keyboard = app.keyboards.firstMatch
                    return keyboard.exists && keyboard.frame.intersects(app.frame)
                }
                let visible = XCTNSPredicateExpectation(predicate: keyboardVisible, object: app)
                guard XCTWaiter.wait(for: [visible], timeout: 5) == .completed else {
                    throw XCTSkip("Enable the simulator software keyboard to verify drag dismissal.")
                }
                let keyboardFrame = app.keyboards.firstMatch.frame
                let origin = app.coordinate(withNormalizedOffset: .zero)
                let start = origin.withOffset(CGVector(dx: app.frame.width / 2,
                                                       dy: keyboardFrame.minY - app.frame.minY - 20))
                let end = origin.withOffset(CGVector(dx: app.frame.width / 2,
                                                     dy: max(140, keyboardFrame.minY - app.frame.minY - 220)))
                start.press(forDuration: 0.1, thenDragTo: end)
                expectation(for: keyboardHidden, evaluatedWith: app.keyboards.firstMatch)
                waitForExpectations(timeout: 5)
                XCTAssertEqual(field.value as? String, "a", title)
            }
            let navigationBar = app.navigationBars[title]
            XCTAssertTrue(navigationBar.exists, title)
            func cancelIsUnobstructed() -> Bool {
                guard cancel.exists, cancel.isHittable else { return false }
                let top = navigationBar.frame.maxY
                let bottom = app.tabBars.firstMatch.exists ? app.tabBars.firstMatch.frame.minY : app.frame.maxY
                let content = CGRect(x: app.frame.minX, y: top, width: app.frame.width,
                                     height: max(0, bottom - top))
                return content.contains(cancel.frame)
            }
            for _ in 0..<6 {
                if cancelIsUnobstructed() { break }
                if cancel.frame.minY < navigationBar.frame.maxY {
                    app.scrollViews.firstMatch.swipeDown()
                } else {
                    app.scrollViews.firstMatch.swipeUp()
                }
            }
            XCTAssertTrue(cancelIsUnobstructed(), "\(title): Cancel must be fully visible below navigation and above tabs")
            cancel.tap()
            let expectedCount = title == "Unfollowers" ? 60 : 20
            let searchCleared = NSPredicate { _, _ in
                guard field.exists, field.placeholderValue == "Search usernames" else { return false }
                let raw = field.value
                let emptyValue = raw == nil || (raw as? String).map {
                    $0.isEmpty || $0 == "Search usernames"
                } == true
                return emptyValue && !cancel.exists && app.staticTexts["\(expectedCount) accounts shown"].exists
            }
            let cleared = XCTNSPredicateExpectation(predicate: searchCleared, object: app)
            XCTAssertEqual(XCTWaiter.wait(for: [cleared], timeout: 5), .completed,
                           "\(title): fieldExists=\(field.exists), value=\(String(reflecting: field.value)), type=\(field.value.map { String(reflecting: type(of: $0)) } ?? "nil")")
            expectation(for: keyboardHidden, evaluatedWith: app.keyboards.firstMatch)
            waitForExpectations(timeout: 5)
        }
    }

    private func selectTab(_ title: String, in app: XCUIApplication) {
        let tab = app.tabBars.buttons[title]
        (tab.exists ? tab : app.buttons[title].firstMatch).tap()
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        for _ in 0..<12 {
            let bottom = app.tabBars.firstMatch.exists ? app.tabBars.firstMatch.frame.minY : app.frame.maxY
            if element.exists && element.isHittable && element.frame.maxY <= bottom { return }
            app.swipeUp()
        }
        XCTAssertTrue(element.exists && element.isHittable)
    }

    func testExitDebugPreservesImportedListsAndRequiresFiveTapsAgain() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PEEL_UI_TEST_STORAGE_DOMAIN"] = "PeelUITests." + UUID().uuidString
        app.launch()
        loadDemoAccounts(app)
        selectTab("Menu", in: app)
        reveal(app.buttons["exitDebugMode"], in: app)
        app.buttons["exitDebugMode"].tap()
        let version = app.buttons["debugVersion"]
        XCTAssertTrue(version.waitForExistence(timeout: 5))
        XCTAssertEqual(version.value as? String, "Debug locked")
        XCTAssertFalse(app.buttons["debugMenu"].exists)
        for _ in 0..<4 { version.tap() }
        XCTAssertFalse(app.alerts["Debug mode activated"].exists)
        version.tap()
        XCTAssertTrue(app.alerts["Debug mode activated"].waitForExistence(timeout: 5))
        app.alerts["Debug mode activated"].buttons["OK"].tap()
        selectTab("Review", in: app)
        XCTAssertTrue(app.staticTexts["60"].firstMatch.exists)
        XCTAssertTrue(app.buttons["Login to Instagram"].exists)
    }

    private func loadDemoAccounts(_ app: XCUIApplication) {
        selectTab("Menu", in: app)
        let version = app.buttons["debugVersion"]
        reveal(version, in: app)
        for _ in 0..<4 { version.tap() }
        XCTAssertEqual(version.value as? String, "Debug locked")
        XCTAssertFalse(app.buttons["debugMenu"].exists)
        version.tap()
        let activation = app.alerts["Debug mode activated"]
        XCTAssertTrue(activation.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["debugMenu"].exists)
        activation.buttons["OK"].tap()
        XCTAssertEqual(version.value as? String, "Debug unlocked")
        let debug = app.buttons["debugMenu"]
        reveal(debug, in: app)
        let debugTop = debug.frame.minY
        let versionBottom = version.frame.maxY
        // Allow one representable rounding step, far smaller than a screen pixel.
        let roundingTolerance = max(debugTop.ulp, versionBottom.ulp)
        XCTAssertGreaterThanOrEqual(debugTop, versionBottom - roundingTolerance)
        debug.tap()
        app.buttons["loadDemoAccounts"].tap()
        let replacement = app.alerts["Replace Saved Lists?"]
        XCTAssertTrue(replacement.waitForExistence(timeout: 5))
        XCTAssertTrue(replacement.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "resets your review progress")).firstMatch.exists)
        replacement.buttons["I Have Backed Up"].tap()
        selectTab("Review", in: app)
        XCTAssertTrue(app.staticTexts["60"].firstMatch.waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Login to Instagram"].exists)
    }

    private func capture(_ name: String, app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
