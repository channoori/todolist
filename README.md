# TodoListApp

iOS 네이티브 할 일 관리 앱

## 기능

- 할 일 추가
- 완료 토글 (체크박스)
- 스와이프로 삭제
- 홈 화면 위젯 (Small / Medium)
- 앱 재시작 후에도 데이터 유지

## 기술 스택

| 항목 | 내용 |
|------|------|
| Language | Swift |
| Platform | iOS 16.0+ |
| UI | UIKit (programmatic, Storyboard 미사용) |
| Architecture | MVC + Clean Architecture (Domain / Data / Presentation) |
| Persistence | UserDefaults + Codable (App Group 공유) |
| Widget | WidgetKit (SwiftUI) |

## 프로젝트 구조

```
TodoListApp/
├── App/                        # AppDelegate, SceneDelegate, DIContainer
├── Domain/
│   ├── Entities/               # TodoItem
│   ├── Repositories/           # Protocol 정의
│   └── UseCases/               # 비즈니스 로직
├── Data/
│   ├── DataSources/            # UserDefaults 영속성
│   └── Repositories/           # Protocol 구현체
└── Presentation/
    └── TodoList/
        ├── View/               # TodoListViewController, TodoCell
        └── ViewModel/          # TodoListViewModel

TodoListWidgetExtension/
├── TodoListWidgetExtension.swift   # TimelineProvider, Widget Entry
└── Views/                          # SmallWidgetView, MediumWidgetView

TodoListAppTests/
├── Domain/                     # UseCase 테스트
├── Data/                       # Repository, DataSource 테스트
├── Presentation/               # ViewController, ViewModel, Cell 테스트
└── Mocks/                      # Mock 객체
```

## 빌드 & 실행

```bash
# Xcode로 열기
open TodoListApp.xcodeproj

# CLI 빌드
xcodebuild -scheme TodoListApp \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  build

# 테스트 (커버리지 포함)
xcodebuild test -scheme TodoListApp \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -enableCodeCoverage YES
```

## 요구사항

- Xcode 15+
- iOS 16.0+
