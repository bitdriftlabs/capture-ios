import Capture
import CaptureMocks
import CaptureSwiftyBeaver
import SwiftyBeaver
import XCTest

final class CaptureSwiftyBeaverIntegrationTests: XCTestCase {
    override func tearDown() {
        SwiftyBeaver.removeAllDestinations()
        super.tearDown()
    }

    func testAddingCaptureSwiftyBeaverLogger() {
        let expectation = self.expectation(description: "all logs are forwarded to Capture logger")
        expectation.expectedFulfillmentCount = 5

        let logger = MockLogging()
        logger.logExpectation = expectation

        Integration.swiftyBeaver().start(with: logger)

        SwiftyBeaver.verbose("Verbose")
        SwiftyBeaver.debug("Debug")
        SwiftyBeaver.info("Info")
        SwiftyBeaver.warning("Warning")
        SwiftyBeaver.error("Error")

        XCTAssertEqual(.completed, XCTWaiter().wait(for: [expectation], timeout: 5))
        XCTAssertEqual(logger.logs.map(\.message), [
            "Verbose",
            "Debug",
            "Info",
            "Warning",
            "Error",
        ])
    }

    func testFieldsPreservedWithoutAndWithContext() {
        let expectation = self.expectation(description: "logs with and without context are forwarded")
        expectation.expectedFulfillmentCount = 2

        let logger = MockLogging()
        logger.logExpectation = expectation

        Integration.swiftyBeaver().start(with: logger)

        SwiftyBeaver.info("Without context")
        SwiftyBeaver.info("With context", context: "  custom context \n")

        XCTAssertEqual(.completed, XCTWaiter().wait(for: [expectation], timeout: 5))
        XCTAssertEqual(logger.logs.count, 2)

        XCTAssertEqual(logger.logs[0].fields?["source"] as? String, "SwiftBeaver")
        XCTAssertNotNil(logger.logs[0].fields?["thread"])
        XCTAssertNil(logger.logs[0].fields?["context"])

        XCTAssertEqual(logger.logs[1].fields?["source"] as? String, "SwiftBeaver")
        XCTAssertNotNil(logger.logs[1].fields?["thread"])
        XCTAssertEqual(logger.logs[1].fields?["context"] as? String, "custom context")
    }
}
