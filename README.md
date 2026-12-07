# 🐾 펫메이트 (PetMate) — iOS 데모

내 펫(사진·움짤) + **퇴근 카운트다운** + **지하철 표시**를
아이폰 **다이나믹 아일랜드 / 잠금화면 실시간 현황(Live Activity)** 에 띄우는 데모 앱입니다.

- SwiftUI + ActivityKit (iOS 16.2+)
- XcodeGen으로 프로젝트 생성 (`project.yml` → `PetMate.xcodeproj`) — **맥 없이도 클라우드에서 빌드** 가능
- 앱 ↔ 위젯 확장이 **App Group**(`group.com.gyumi.petmate`)으로 커스텀 펫 이미지를 공유

## 폴더 구조

```
ios-pet-widget-demo/
├── project.yml                  ← XcodeGen 프로젝트 정의 (타깃 2개)
├── codemagic.yaml               ← Codemagic 클라우드 빌드 설정 (3가지 워크플로)
├── CLOUD_MAC_GUIDE.md           ← ★ 맥 없이 내 아이폰에 띄우는 방법 (한국어)
├── Shared/
│   ├── PetMateAttributes.swift  ← ActivityAttributes / ContentState
│   └── PetImageStore.swift      ← App Group에 펫 사진 저장·불러오기
├── PetMateApp/                  ← 아이폰 앱
│   ├── PetMateApp.swift
│   ├── ContentView.swift        ← 사진 고르기 · 퇴근 시간 · 시작/업데이트/종료
│   ├── LiveActivityManager.swift
│   ├── PetViews.swift           ← 기본 펫(몽글이) · 움짤 재생 · 섬 미리보기
│   ├── Assets.xcassets/         ← 앱 아이콘 · 강조색
│   ├── Info.plist               ← NSSupportsLiveActivities = YES
│   └── PetMateApp.entitlements  ← App Group
└── PetMateWidget/               ← 위젯 확장
    ├── PetMateWidgetBundle.swift
    ├── PetMateLiveActivity.swift ← Lock Screen + compactLeading/Trailing/minimal/expanded
    ├── Info.plist               ← NSExtensionPointIdentifier = com.apple.widgetkit-extension
    └── PetMateWidget.entitlements
```

## 빌드 (맥이 있을 때)

```bash
brew install xcodegen
cd ios-pet-widget-demo
xcodegen generate
open PetMate.xcodeproj      # Signing & Capabilities 에서 Team 선택 후 실행
```

## 맥이 없을 때

👉 **[CLOUD_MAC_GUIDE.md](CLOUD_MAC_GUIDE.md)** 를 그대로 따라 하세요.
GitHub 업로드 → Codemagic 빌드 → (유료 계정) TestFlight 설치 순서로 정리해 두었습니다.

## 지금 되는 것 / 안 되는 것

| 구분 | 내용 |
|---|---|
| ✅ | 앨범에서 고른 사진·움짤을 다이나믹 아일랜드/잠금화면에 표시 |
| ✅ | 초 단위로 줄어드는 퇴근 카운트다운 (앱을 닫아도 계속) |
| ✅ | 지하철 표시 문구, 펫 한마디, 펫 이름 |
| ✅ | 다이나믹 아일랜드 4종 뷰 + 잠금화면 배너 + 앱 내 미리보기 |
| ⚠️ | 움짤은 **앱 화면에서만** 움직입니다 (Live Activity는 정지 이미지 전용 — 애플 제약) |
| ⚠️ | 실시간 지하철 도착 정보는 아직 **표시용 문구**입니다 (API 연동은 다음 단계) |
| ⚠️ | Live Activity는 OS가 **최대 8시간**까지만 유지합니다 |
| ❌ | 홈화면 아이콘 위를 캐릭터가 돌아다니는 기능은 iOS에서 불가능 (안드로이드 전용) |
