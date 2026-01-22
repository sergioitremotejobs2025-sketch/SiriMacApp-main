import XCTest
@testable import SiriMacApp

@MainActor
final class ViewModelLifecycleTests: XCTestCase {

    private func makeFactory() -> ServiceFactory {
        let container = DependencyInjectionContainer()
        return ServiceFactory(container: container)
    }

    func testTaskListViewModelLifecycle() async {
        let vm = TaskListViewModel(serviceFactory: makeFactory())

        // Not initialized or visible by default
        XCTAssertFalse((vm as AnyObject).responds(to: NSSelectorFromString("isInitialized")), "Add isInitialized to TaskListViewModel")
        XCTAssertFalse((vm as AnyObject).responds(to: NSSelectorFromString("isVisible")), "Add isVisible to TaskListViewModel")

        // Expect lifecycle methods to exist
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("initialize")), "Add initialize() to TaskListViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("onAppear")), "Add onAppear() to TaskListViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("onDisappear")), "Add onDisappear() to TaskListViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("dispose")), "Add dispose() to TaskListViewModel")
    }

    func testNoteListViewModelLifecycle() async {
        let vm = NoteListViewModel(serviceFactory: makeFactory())

        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("initialize")), "Add initialize() to NoteListViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("onAppear")), "Add onAppear() to NoteListViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("onDisappear")), "Add onDisappear() to NoteListViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("dispose")), "Add dispose() to NoteListViewModel")
    }

    func testProjectListViewModelLifecycle() async {
        let vm = ProjectListViewModel(serviceFactory: makeFactory())

        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("initialize")), "Add initialize() to ProjectListViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("onAppear")), "Add onAppear() to ProjectListViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("onDisappear")), "Add onDisappear() to ProjectListViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("dispose")), "Add dispose() to ProjectListViewModel")
    }

    func testCompositeViewModelLifecycle() async {
        let vm = CompositeViewModel(serviceFactory: makeFactory())

        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("initialize")), "Add initialize() to CompositeViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("onAppear")), "Add onAppear() to CompositeViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("onDisappear")), "Add onDisappear() to CompositeViewModel")
        XCTAssertTrue((vm as AnyObject).responds(to: NSSelectorFromString("dispose")), "Add dispose() to CompositeViewModel")
    }
}


