import XCTest

/// Captures the README screenshots in Persian and English with fictional data.
/// Runs only when the test runner gets BATSIGN_SCREENSHOTS=1 (CI passes TEST_RUNNER_BATSIGN_SCREENSHOTS=1),
/// so the regular UI test job is unaffected. A missing element is recorded and the run goes on.
final class ReadmeScreenshotUITests: XCTestCase {
    private struct Strings {
        let favorites, recents, contacts, keypad, messages: String
        let settings, ringtone: String
        let person: String
        let scan: String
        let cancel: String
    }

    private static let strings: [String: Strings] = [
        "en": Strings(favorites: "Favorites", recents: "Recents", contacts: "Contacts", keypad: "Keypad",
                      messages: "Messages", settings: "Settings", ringtone: "Ringtone", person: "Sara Ahmadi", scan: "Scan QR Code", cancel: "Cancel"),
        "fa": Strings(favorites: "علاقه‌مندی‌ها", recents: "تماس‌های اخیر", contacts: "مخاطبان",
                      keypad: "صفحهٔ شماره‌گیری", messages: "پیام‌ها", settings: "تنظیمات", ringtone: "زنگ تماس", person: "سارا احمدی",
                      scan: "اسکن کد QR", cancel: "لغو")
    ]

    private var missing: [String] = []

    override func setUpWithError() throws {
        try super.setUpWithError()
        guard ProcessInfo.processInfo.environment["BATSIGN_SCREENSHOTS"] == "1" else {
            throw XCTSkip("Set BATSIGN_SCREENSHOTS=1 to capture the README screenshots.")
        }
        continueAfterFailure = true
    }

    @MainActor
    func testCaptureReadmeScreenshots() {
        for language in ["fa", "en"] {
            guard let strings = Self.strings[language] else { continue }
            captureTabs(language, strings)
            captureMessages(language, strings)
            captureSettings(language, strings)
            captureConnection(language, strings)
            captureAbout(language, strings)
            captureInCall(language, strings)
            captureSetup(language, strings)
        }
        let report = missing.isEmpty ? "All screens captured." : missing.joined(separator: "\n")
        let attachment = XCTAttachment(string: report)
        attachment.name = "ios-screenshot-report"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    // MARK: Screens

    @MainActor
    private func captureTabs(_ language: String, _ strings: Strings) {
        let app = launch(language: language, seed: true, connected: true)
        if openTab(strings.favorites, in: app, step: "01-favorites") {
            _ = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", strings.person)).firstMatch
                .waitForExistence(timeout: 5)
            capture(language, "01-favorites", in: app)
        }
        if openTab(strings.recents, in: app, step: "02-recents") {
            capture(language, "02-recents", in: app)
        }
        if openTab(strings.contacts, in: app, step: "03-contacts") {
            capture(language, "03-contacts", in: app)
            if tap(app.staticTexts[strings.person].firstMatch, step: "04-contact-detail") {
                capture(language, "04-contact-detail", in: app)
            }
        }
        if openTab(strings.keypad, in: app, step: "05-keypad") {
            for digit in ["0", "9", "1", "2", "5", "5", "5", "0", "1", "0", "1"] {
                let key = app.buttons[digit].firstMatch
                guard key.waitForExistence(timeout: 3) else {
                    note("05-keypad: key \(digit)")
                    break
                }
                key.tap()
            }
            capture(language, "05-keypad", in: app)
        }
        app.terminate()
    }

    @MainActor
    private func captureMessages(_ language: String, _ strings: Strings) {
        let app = launch(language: language, seed: true, connected: true)
        if openTab(strings.messages, in: app, step: "06-messages") {
            _ = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", strings.person)).firstMatch
                .waitForExistence(timeout: 5)
            capture(language, "06-messages", in: app)
            let thread = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", strings.person)).firstMatch
            if tap(thread, step: "07-conversation") {
                capture(language, "07-conversation", in: app)
            }
        }
        app.terminate()

        let compose = launch(language: language, seed: true, connected: true)
        if openTab(strings.messages, in: compose, step: "08-new-message"),
           tap(compose.buttons["messages.compose"].firstMatch, step: "08-new-message") {
            _ = compose.buttons["newMessage.cancel"].waitForExistence(timeout: 5)
            // The first keyboard on a fresh simulator shows a one-time swipe-typing tip.
            let tip = compose.buttons["Continue"].firstMatch
            if tip.waitForExistence(timeout: 2) { tip.tap() }
            capture(language, "08-new-message", in: compose)
        }
        compose.terminate()
    }

    @MainActor
    private func captureSettings(_ language: String, _ strings: Strings) {
        let app = launch(language: language, seed: true, connected: true)
        guard openSettings(in: app, strings, step: "09-settings") else {
            app.terminate()
            return
        }
        capture(language, "09-settings", in: app)
        if tap(app.buttons["settings.personalization"].firstMatch, step: "10-personalization") {
            capture(language, "10-personalization", in: app)
            if tap(app.buttons["personalization.ringtone"].firstMatch, step: "12-ringtone") {
                capture(language, "12-ringtone", in: app)
                goBack(from: strings.ringtone, in: app)
            }
            // Form rows load lazily, so scroll until the icon picker is on screen.
            let icon = app.buttons["appIcon.Default"].firstMatch
            var swipes = 0
            while !(icon.exists && icon.isHittable) && swipes < 5 {
                app.swipeUp()
                swipes += 1
                settle(0.6)
            }
            if icon.exists {
                capture(language, "11-app-icon", in: app)
            } else {
                note("11-app-icon")
            }
        }
        app.terminate()
    }

    @MainActor
    private func captureAbout(_ language: String, _ strings: Strings) {
        let app = launch(language: language, seed: true, connected: true)
        if openSettings(in: app, strings, step: "15-about") {
            let about = app.buttons["settings.about"].firstMatch
            var swipes = 0
            while !(about.exists && about.isHittable) && swipes < 6 {
                app.swipeUp()
                swipes += 1
                settle(0.6)
            }
            if tap(about, step: "15-about") {
                settle(1)
                capture(language, "15-about", in: app)
            }
        }
        app.terminate()
    }

    @MainActor
    private func captureConnection(_ language: String, _ strings: Strings) {
        let app = launch(language: language, seed: true, connected: true)
        if openSettings(in: app, strings, step: "13-connection-status"),
           tap(app.buttons["settings.android"].firstMatch, step: "13-connection-status") {
            _ = app.buttons["android.testConnection"].waitForExistence(timeout: 5)
            capture(language, "13-connection-status", in: app)
        }
        app.terminate()
    }

    @MainActor
    private func captureInCall(_ language: String, _ strings: Strings) {
        let app = launch(language: language, seed: true, connected: true, inCall: true)
        if app.staticTexts[strings.person].firstMatch.waitForExistence(timeout: 10) {
            settle(2)
            capture(language, "14-in-call", in: app)
        } else {
            note("14-in-call")
        }
        app.terminate()
    }

    @MainActor
    private func captureSetup(_ language: String, _ strings: Strings) {
        let welcome = launch(language: language, seed: false, setupComplete: false, reset: true)
        let scan = welcome.buttons[strings.scan].firstMatch
        if scan.waitForExistence(timeout: 10) {
            capture(language, "20-welcome", in: welcome)
            if tap(scan, step: "21-pairing"), welcome.buttons[strings.cancel].firstMatch.waitForExistence(timeout: 5) {
                capture(language, "21-pairing", in: welcome)
            } else {
                note("21-pairing")
            }
        } else {
            note("20-welcome")
            note("21-pairing")
        }
        welcome.terminate()

        // Linked but not set up yet: the notifications step.
        let setup = launch(language: language, seed: true, setupComplete: false)
        if setup.staticTexts["setup.title"].firstMatch.waitForExistence(timeout: 10) {
            capture(language, "22-notifications", in: setup)
        } else {
            note("22-notifications")
        }
        setup.terminate()
    }

    // MARK: Helpers

    @MainActor
    private func launch(language: String, seed: Bool, connected: Bool = false, inCall: Bool = false,
                        setupComplete: Bool = true, reset: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing-offline", "-ezcall.language", language,
                               "-BatSignAppearance", "Light", "-ezcall.minimumSupportedBuild", "0",
                               "-BatSignPhoneLayout", "Classic",
                               "-setupComplete", setupComplete ? "YES" : "NO"]
        if seed { app.launchArguments.append("--ui-testing-seed-screenshots") }
        if reset { app.launchArguments.append("--ui-testing-reset") }
        if connected { app.launchArguments.append("--ui-testing-connected") }
        if inCall { app.launchArguments.append("--ui-testing-in-call") }
        app.launch()
        return app
    }

    @MainActor
    private func openTab(_ title: String, in app: XCUIApplication, step: String) -> Bool {
        let tab = app.tabBars.buttons[title].firstMatch
        if tab.waitForExistence(timeout: 10) {
            return tap(tab, step: step)
        }
        return tap(app.buttons[title].firstMatch, step: step, timeout: 2)
    }

    @MainActor
    private func openSettings(in app: XCUIApplication, _ strings: Strings, step: String) -> Bool {
        guard tap(app.buttons[strings.settings].firstMatch, step: step, timeout: 10) else { return false }
        return app.buttons["settings.android"].firstMatch.waitForExistence(timeout: 5)
    }

    @MainActor
    private func goBack(from title: String, in app: XCUIApplication) {
        let back = app.navigationBars[title].buttons.firstMatch
        if back.waitForExistence(timeout: 3), back.isHittable { back.tap() }
        settle(1)
    }

    /// Taps an element once it appears; records the step and returns false when it doesn't.
    @MainActor
    @discardableResult
    private func tap(_ element: XCUIElement, step: String, timeout: TimeInterval = 6) -> Bool {
        guard element.waitForExistence(timeout: timeout) else {
            note(step)
            return false
        }
        if element.isHittable {
            element.tap()
        } else {
            element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        settle(1)
        return true
    }

    @MainActor
    private func note(_ step: String) {
        missing.append("Not captured: \(step)")
    }

    @MainActor
    private func settle(_ seconds: TimeInterval = 1.2) {
        _ = XCTWaiter.wait(for: [XCTestExpectation(description: "Let the screen settle")], timeout: seconds)
    }

    @MainActor
    private func capture(_ language: String, _ name: String, in app: XCUIApplication) {
        settle()
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "ios-\(language)-\(name)"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
