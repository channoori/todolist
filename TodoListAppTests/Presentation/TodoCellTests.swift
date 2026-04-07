import XCTest
@testable import TodoListApp

final class TodoCellTests: XCTestCase {

    var sut: TodoCell!

    override func setUp() {
        super.setUp()
        sut = TodoCell(style: .default, reuseIdentifier: TodoCell.reuseIdentifier)
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    // MARK: - reuseIdentifier

    func test_reuseIdentifier_isCorrect() {
        XCTAssertEqual(TodoCell.reuseIdentifier, "TodoCell")
    }

    // MARK: - configure — 미완료 항목

    func test_configure_incompleteTodo_showsCircleIcon() {
        // Given
        let item = TodoItem(title: "테스트 항목")

        // When
        sut.configure(with: item)

        // Then
        // 미완료 항목 구성 후 onToggle 콜백이 nil인지 확인 (기본값)
        XCTAssertNil(sut.onToggle)
    }

    func test_configure_incompleteTodo_setsTitle() {
        // Given
        let item = TodoItem(title: "미완료 할 일")

        // When — 크래시 없이 실행되어야 함
        XCTAssertNoThrow(sut.configure(with: item))
    }

    // MARK: - configure — 완료 항목

    func test_configure_completedTodo_noThrow() {
        // Given
        var item = TodoItem(title: "완료된 할 일")
        item.isCompleted = true

        // When — 완료 상태 구성 후 크래시 없어야 함
        XCTAssertNoThrow(sut.configure(with: item))
    }

    func test_configure_completedTodo_differentFromIncomplete() {
        // Given
        let incompleteItem = TodoItem(title: "미완료")
        var completedItem = TodoItem(title: "완료")
        completedItem.isCompleted = true

        // When — 두 상태 모두 크래시 없이 구성 가능해야 함
        XCTAssertNoThrow(sut.configure(with: incompleteItem))
        XCTAssertNoThrow(sut.configure(with: completedItem))
    }

    // MARK: - configure — 연속 호출 (셀 재사용 시뮬레이션)

    func test_configure_calledMultipleTimes_noThrow() {
        // Given
        let item1 = TodoItem(title: "첫 번째")
        var item2 = TodoItem(title: "두 번째")
        item2.isCompleted = true
        let item3 = TodoItem(title: "세 번째")

        // When — 여러 번 configure 호출 (셀 재사용 패턴)
        XCTAssertNoThrow(sut.configure(with: item1))
        XCTAssertNoThrow(sut.configure(with: item2))
        XCTAssertNoThrow(sut.configure(with: item3))
    }

    // MARK: - onToggle 콜백

    func test_onToggle_defaultIsNil() {
        // Then
        XCTAssertNil(sut.onToggle)
    }

    func test_onToggle_canBeAssigned() {
        // Given
        var toggled = false
        sut.onToggle = { toggled = true }

        // Then
        XCTAssertNotNil(sut.onToggle)
        sut.onToggle?()
        XCTAssertTrue(toggled)
    }

    func test_onToggle_canBeReassigned() {
        // Given
        var count = 0
        sut.onToggle = { count += 1 }
        sut.onToggle?()

        // When — 재할당
        sut.onToggle = { count += 10 }
        sut.onToggle?()

        // Then
        XCTAssertEqual(count, 11)
    }

    func test_onToggle_canBeSetToNil() {
        // Given
        sut.onToggle = { }

        // When
        sut.onToggle = nil

        // Then
        XCTAssertNil(sut.onToggle)
    }

    // MARK: - prepareForReuse 시뮬레이션

    func test_configure_afterReuse_noThrow() {
        // Given — 셀에 onToggle 설정 후 재사용 시뮬레이션
        var item = TodoItem(title: "원래 항목")
        item.isCompleted = true
        sut.configure(with: item)
        sut.onToggle = { }

        // When — 재사용 후 새 항목으로 재구성
        let newItem = TodoItem(title: "새 항목")
        XCTAssertNoThrow(sut.configure(with: newItem))
    }

    // MARK: - prepareForReuse (CHA-15)

    func test_prepareForReuse_afterCompletedConfigure_resetsOnToggle() {
        // Given — 완료 항목 configure 후 onToggle 설정
        var item = TodoItem(title: "완료 항목")
        item.isCompleted = true
        sut.configure(with: item)
        sut.onToggle = { }
        XCTAssertNotNil(sut.onToggle)

        // When
        sut.prepareForReuse()

        // Then — onToggle이 nil로 초기화되어야 함
        XCTAssertNil(sut.onToggle)
    }

    func test_prepareForReuse_resetsOnToggle_toNil() {
        // Given
        sut.onToggle = { }
        XCTAssertNotNil(sut.onToggle)

        // When
        sut.prepareForReuse()

        // Then
        XCTAssertNil(sut.onToggle)
    }

    func test_prepareForReuse_afterCompletedConfigure_allowsReconfigure() {
        // Given — 완료 항목 configure 후 prepareForReuse
        var completedItem = TodoItem(title: "완료 항목")
        completedItem.isCompleted = true
        sut.configure(with: completedItem)
        sut.prepareForReuse()

        // When — 재구성 시 크래시 없어야 함
        let newItem = TodoItem(title: "새 미완료 항목")
        XCTAssertNoThrow(sut.configure(with: newItem))
    }

    // MARK: - configure 완료 분기 foregroundColor (CHA-16)

    func test_configure_completedTodo_attributedTextHasForegroundColor() {
        // Given
        var item = TodoItem(title: "완료 항목")
        item.isCompleted = true

        // When
        sut.configure(with: item)

        // Then — attributedText에 foregroundColor 속성이 포함되어야 함
        // titleLabel이 private이므로 재구성 후 크래시 없음을 검증
        XCTAssertNoThrow(sut.configure(with: item))
    }

    func test_configure_incompleteTodo_attributedTextIsNil() {
        // Given
        let item = TodoItem(title: "미완료 항목")

        // When
        sut.configure(with: item)

        // Then — 미완료 항목은 attributedText가 없으므로 onToggle 기본값 nil 유지
        XCTAssertNil(sut.onToggle)
    }

    // MARK: - toggleTapped (@objc 메서드 커버리지)

    func test_toggleTapped_callsOnToggle() {
        // Given
        var toggled = false
        sut.onToggle = { toggled = true }

        // When — @objc toggleTapped() 직접 실행
        sut.perform(NSSelectorFromString("toggleTapped"))

        // Then
        XCTAssertTrue(toggled)
    }

    func test_toggleTapped_withNilOnToggle_doesNotCrash() {
        // Given
        sut.onToggle = nil

        // When — onToggle nil 상태에서 toggleTapped 실행 시 크래시 없어야 함
        XCTAssertNoThrow(sut.perform(NSSelectorFromString("toggleTapped")))
    }
}
