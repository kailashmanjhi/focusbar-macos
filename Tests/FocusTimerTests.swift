import XCTest
import Combine
@testable import FocusBar

final class FocusTimerTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        // Clear UserDefaults to ensure clean test environment
        UserDefaults.standard.removeObject(forKey: "savedTaskTitle")
        UserDefaults.standard.removeObject(forKey: "savedDuration")
    }

    func testInitialState() {
        let viewModel = FocusTimerViewModel()
        XCTAssertEqual(viewModel.duration, 25 * 60)
        XCTAssertEqual(viewModel.timeRemaining, 25 * 60)
        XCTAssertFalse(viewModel.isRunning)
        XCTAssertEqual(viewModel.progress, 0.0)
    }
    
    func testPresets() {
        let viewModel = FocusTimerViewModel()
        
        viewModel.setPreset(minutes: 15)
        XCTAssertEqual(viewModel.duration, 15 * 60)
        XCTAssertEqual(viewModel.timeRemaining, 15 * 60)
        
        viewModel.setPreset(minutes: 50)
        XCTAssertEqual(viewModel.duration, 50 * 60)
        XCTAssertEqual(viewModel.timeRemaining, 50 * 60)
    }
    
    func testPresetsClamping() {
        let viewModel = FocusTimerViewModel()
        
        // Test lower bound clamp (should clamp to 1 minute)
        viewModel.setPreset(minutes: 0)
        XCTAssertEqual(viewModel.duration, 1 * 60)
        XCTAssertEqual(viewModel.timeRemaining, 1 * 60)
        
        // Test upper bound clamp (should clamp to 180 minutes)
        viewModel.setPreset(minutes: 200)
        XCTAssertEqual(viewModel.duration, 180 * 60)
        XCTAssertEqual(viewModel.timeRemaining, 180 * 60)
    }
    
    func testStartPauseReset() {
        let viewModel = FocusTimerViewModel()
        
        viewModel.start()
        XCTAssertTrue(viewModel.isRunning)
        
        viewModel.pause()
        XCTAssertFalse(viewModel.isRunning)
        
        viewModel.setPreset(minutes: 25)
        viewModel.timeRemaining = 10 * 60
        viewModel.reset()
        XCTAssertFalse(viewModel.isRunning)
        XCTAssertEqual(viewModel.timeRemaining, 25 * 60)
    }
    
    func testTimerCountdown() {
        let viewModel = FocusTimerViewModel()
        viewModel.duration = 10
        viewModel.timeRemaining = 10
        
        viewModel.start()
        
        let expectation = XCTestExpectation(description: "Timer ticks down")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            XCTAssertLessThan(viewModel.timeRemaining, 10)
            XCTAssertGreaterThanOrEqual(viewModel.timeRemaining, 7)
            viewModel.pause()
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 4.0)
    }
    
    func testTaskTitleEditingAndPersistence() {
        let viewModel = FocusTimerViewModel()
        let uniqueTitle = "Test Task Title XYZ"
        viewModel.taskTitle = uniqueTitle
        
        // Re-instantiate and verify from persisted storage
        let secondViewModel = FocusTimerViewModel()
        XCTAssertEqual(secondViewModel.taskTitle, uniqueTitle)
    }
}
