//
//  HarmonicaNotepadUITestsLaunchTests.swift
//  HarmonicaNotepadUITests
//
//  Created by Volodymyr Mudrik on 11.07.2024.
//

import XCTest

final nonisolated class HarmonicaNotepadUITestsLaunchTests: XCTestCase {
    override static var runsForEachTargetApplicationUIConfiguration: Bool {
        true
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunch() {
        let app = XCUIApplication()
        app.launch()

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Launch Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
