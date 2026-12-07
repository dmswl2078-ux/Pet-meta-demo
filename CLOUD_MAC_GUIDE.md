# 맥 없이 내 아이폰에 띄우는 방법

펫메이트 데모를 **아이폰 실제 기기**에 올려서 다이나믹 아일랜드/잠금화면을 직접 보는 방법을
순서대로 정리했어요. 맥이 없어도 끝까지 갈 수 있습니다.

---

## 0. 먼저 알아 둘 것 (30초)

- 아이폰 앱은 **애플 서명**이 있어야 기기에 설치됩니다. 서명에는 두 종류가 있어요.
  - **무료 Apple ID(개인 팀)** → 7일짜리 서명. 맥/PC에 케이블로 연결해서 넣어야 하고, 7일마다 다시 넣어야 해요.
  - **유료 Apple Developer Program(연 $99)** → TestFlight로 **맥 없이, 케이블 없이** 설치. 앱스토어 판매도 이 계정으로 합니다.
- 앱을 **팔 계획**이라면 유료 계정은 어차피 필요해요. 그래서 추천 순서는
  **① 무료로 코드가 빌드되는지 확인 → ② 유료 계정 결제 → ③ TestFlight로 설치** 입니다.

### 길 비교

| 길 | 비용 | 맥 필요 | 아이폰 설치 | 추천 |
|---|---|---|---|---|
| **A. Codemagic + TestFlight** | 연 $99 | ❌ | TestFlight 앱에서 설치 | ★ 가장 편함, 판매 예정이면 필수 |
| B. Codemagic + Ad Hoc IPA | 연 $99 | ❌ | 아이폰 UDID 등록 후 설치 | A보다 손이 많이 감 |
| C. Codemagic + Sideloadly | 0원 | ❌ (윈도우 PC 필요) | 케이블 연결, 7일마다 재설치 | 돈 안 쓰고 먼저 맛보기 |
| D. 클라우드 맥 대여 + Xcode | 시간당 과금(+$99) | ❌ | 클라우드 맥에 아이폰을 못 꽂아서 결국 A/B 필요 | 코드 고칠 때만 |

> 지인 중에 맥 쓰는 분이 있으면 **그분 맥에 10분만 빌려서** Xcode로 실행하는 게 가장 빠릅니다.
> (아래 "부록: 맥을 빌렸을 때" 참고)

---

## 1. 준비물 체크리스트

- [ ] 아이폰 (iOS **16.2 이상**) — 설정 > 일반 > 소프트웨어 업데이트에서 확인
- [ ] Apple ID
- [ ] GitHub 계정 (무료) — github.com
- [ ] Codemagic 계정 (무료) — codemagic.io (GitHub로 로그인)
- [ ] 이 프로젝트 폴더(`ios-pet-widget-demo.zip`) — 압축을 풀어 두세요

---

## 2. 무료로 "빌드가 되는지" 먼저 확인하기 (5~15분, 결제 없음)

여기서 성공하면 코드에는 문제가 없다는 뜻이에요. 실패하면 **로그 마지막 30줄**을 저한테 주세요.

### 2-1. GitHub에 올리기 (브라우저만으로)

1. github.com 로그인 → 오른쪽 위 **+** → **New repository**
2. Repository name: `petmate-ios` · **Private** 선택 → **Create repository**
3. 저장소 첫 화면의 **"uploading an existing file"** 링크 클릭
4. 압축을 푼 `ios-pet-widget-demo` 폴더를 열고, **폴더 안의 내용물 전체**를 끌어다 놓기
   - `project.yml`, `codemagic.yaml`, `README.md`, `CLOUD_MAC_GUIDE.md`, `Shared/`, `PetMateApp/`, `PetMateWidget/`
   - ⚠️ `ios-pet-widget-demo` 폴더 자체를 넣으면 한 단계 더 들어가서 Codemagic이 파일을 못 찾아요.
5. 아래 **Commit changes** 클릭

### 2-2. Codemagic에서 빌드

1. codemagic.io → **GitHub로 로그인** → **Add application**
2. `petmate-ios` 저장소 선택 → **Finish**
3. 워크플로 목록에서 **`PetMate · Simulator build (no signing)`** 선택 → **Start new build**
4. 끝나면 초록 체크 ✅ + Artifacts 에 `PetMate.app` 이 생깁니다

> 이 빌드는 **시뮬레이터용**이라 아이폰에 설치할 수는 없어요.
> "코드가 정상이다"를 무료로 확인하는 단계입니다.

---

## 3. A길 — 유료 계정 + TestFlight (맥 없이, 가장 편한 길)

### 3-1. Apple Developer Program 가입

1. developer.apple.com/programs → **Enroll**
2. 개인(Individual)로 진행, 연 $99 결제 (카드). 신분 확인까지 보통 하루~이틀
3. 승인되면 developer.apple.com > **Certificates, Identifiers & Profiles** 사용 가능

### 3-2. App ID 2개 + App Group 등록 (한 번만)

1. **Identifiers > App Groups > +** → `group.com.gyumi.petmate` 등록
   (설명은 "PetMate shared container")
2. **Identifiers > App IDs > +**
   - App ID: `com.gyumi.petmate` (App)
   - Capabilities에서 **App Groups** 체크 → 위에서 만든 그룹 선택
3. 똑같이 하나 더: `com.gyumi.petmate.widget` (App) → **App Groups** 체크 → 같은 그룹 선택

> 이 두 App ID가 **같은 App Group**을 쓰기 때문에 앱에서 고른 펫 사진을 위젯(다이나믹 아일랜드)이 읽을 수 있어요.

### 3-3. App Store Connect에 앱 만들기

1. appstoreconnect.apple.com > **My Apps > +** > **New App**
2. 플랫폼 iOS · 이름 `펫메이트` · 기본 언어 한국어 · 번들 ID `com.gyumi.petmate` · SKU `petmate001`

### 3-4. Codemagic에 서명 키 연결

1. appstoreconnect.apple.com > **Users and Access > Integrations > App Store Connect API**
2. **+** 로 키 생성 (권한: **App Manager** 이상) → `AuthKey_XXXX.p8` 파일은 **한 번만** 받을 수 있으니 잘 보관
3. 메모: **Issuer ID**, **Key ID**
4. codemagic.io > 오른쪽 위 **Teams > Integrations > Developer Portal**
5. **App Store Connect API key** 추가, 이름을 **`PetMateASC`** 로 (codemagic.yaml에 이 이름이 들어 있어요)

### 3-5. 빌드 → TestFlight

1. codemagic.io > 해당 앱 > 워크플로 **`PetMate · TestFlight`** → **Start new build**
2. 성공하면 build/ios/ipa 에 `.ipa` 가 생기고 App Store Connect로 자동 업로드
3. appstoreconnect.apple.com > **TestFlight** 에 빌드가 뜨기까지 10~30분
4. **Users and Access** 에 본인 Apple ID를 사용자(Developer 권한)로 추가 → **TestFlight > Internal Testing** 에 테스터로 등록
   (내부 테스터는 심사가 없어서 바로 설치됩니다)
5. 아이폰에 **TestFlight** 앱 설치 → 초대 수락 → 펫메이트 설치

> 매번 빌드할 때마다 빌드 번호가 올라가야 해요. `project.yml` 의 `CURRENT_PROJECT_VERSION` 을 1씩 올리거나,
> Codemagic에서 `agvtool next-version -all` 을 스크립트로 넣으면 자동화됩니다.

### 3-6. 아이폰에서 켜기

1. 앱 실행 → 설정 > **펫메이트 > 실시간 현황(Live Activities)** 켜짐 확인
2. 퇴근 시간 선택 → **다이나믹 아일랜드 시작**
3. 앱을 홈으로 내리면 상단 알약(아이폰 14 Pro 이상) 또는 **잠금화면**에 펫과 카운트다운이 나타납니다

---

## 4. C길 — 돈 안 쓰고 먼저 확인 (윈도우 PC 필요)

무료 Apple ID로 서명하는 방법입니다. **7일마다 다시 설치**해야 하고, 위젯 확장 때문에 실패할 수도 있어요.

1. Codemagic에서 워크플로 **`PetMate · Unsigned IPA (for Sideloadly)`** 실행
2. Artifacts에서 `PetMate-unsigned.ipa` 다운로드
3. 윈도우 PC에 **Sideloadly** 설치 (sideloadly.io) + iTunes(또는 Apple Devices 앱) 설치
4. 아이폰을 케이블로 연결 → Sideloadly에 IPA 드래그 → Apple ID 입력 → **Start**
5. 아이폰 **설정 > 일반 > VPN 및 기기 관리**에서 개발자 앱 신뢰
6. ⚠️ 7일 뒤 앱이 안 열리면 같은 과정을 다시 (앱 데이터는 유지되지 않을 수 있어요)
7. 실패 메시지가 "extension" 관련이면 → A길(유료)로 가는 게 빠릅니다

---

## 5. D길 — 클라우드 맥 대여 (코드를 고칠 때)

MacinCloud, Scaleway, AWS EC2 mac 같은 서비스에서 **시간당 과금**으로 맥을 빌릴 수 있어요.

1. 원격 데스크톱으로 접속 → App Store에서 **Xcode** 설치 (10GB, 30~60분)
2. 터미널:
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   brew install xcodegen
   cd ~/Downloads/ios-pet-widget-demo
   xcodegen generate
   open PetMate.xcodeproj
   ```
3. Xcode > PetMateApp 타깃 > **Signing & Capabilities** > Team 선택
   (App Groups에 `group.com.gyumi.petmate` 가 보이는지 확인)
4. 아이폰을 꽂을 수 없으므로 실기기 실행은 안 됩니다 →
   **Product > Archive > Distribute App > Ad Hoc**(유료 계정 + 기기 UDID 등록 필요) 또는 A길의 TestFlight 사용

---

## 6. 아이폰에서 확인하는 순서

1. 앱 첫 실행 → **설정 > 펫메이트 > 실시간 현황** 이 켜져 있는지 확인 (iOS 16.2부터 앱별 토글이 있어요)
2. **사진 · 움짤(GIF) 고르기** 로 내 펫 사진 선택 → 상단 미리보기에 바로 반영
3. 퇴근 시간 선택 (테스트할 땐 **빠른 설정 > 1분 뒤**)
4. **다이나믹 아일랜드 시작** → 앱을 백그라운드로
5. 홈 화면 상단 알약(14 Pro 이상) 또는 **잠금화면**에서 확인
6. 알약을 길게 누르면 펫 이름 · 한마디 · 지하철 표시가 펼쳐집니다

> 아이폰 14/15 **일반 모델·SE**는 다이나믹 아일랜드가 없어서 **잠금화면에서만** 보입니다.
> 앱 안의 "미리보기" 카드로 느낌은 확인할 수 있어요.

⏰ **8시간 제한**: iOS는 Live Activity를 최대 8시간까지만 유지합니다.
아침 9시에 켜면 오후 5시쯤 사라지니, 하루 종일 쓰려면 점심때 한 번 다시 시작해 주세요.

---

## 7. 자주 막히는 곳

| 증상 | 원인 / 해결 |
|---|---|
| `Signing for "PetMateApp" requires a development team` | Xcode > Signing & Capabilities > Team 선택. Codemagic이면 yaml의 `ios_signing` 설정 확인 |
| `App Group 'group.com.gyumi.petmate' is not registered` | developer.apple.com > Identifiers > App Groups 에 등록하고, 두 App ID에 연결 |
| `Provisioning profile doesn't include the App Groups capability` | 두 App ID에 App Group을 연결한 뒤 프로파일을 **다시 생성** |
| 다이나믹 아일랜드가 안 보여요 | ① 실시간 현황 토글 ② 앱을 한 번 포그라운드에서 실행 ③ 14 Pro 이상 기종인지 ④ 8시간 지났는지 |
| 잠금화면에 안 보여요 | 설정 > 펫메이트 > 실시간 현황 ON, 잠금화면에 다른 알림이 많이 쌓여 있으면 정리 |
| 커스텀 사진이 섬에 안 나와요 | App Group 권한 문제. `PetImageStore.appGroupID` 와 entitlements의 그룹 문자열이 같은지 확인 |
| 빌드는 되는데 아이콘이 기본값 | `Assets.xcassets/AppIcon.appiconset` 의 이미지를 내 아이콘으로 교체 |
| `Multiple commands produce Info.plist` | `project.yml` 의 sources excludes 에 `Info.plist` 가 들어 있는지 확인 (이미 처리됨) |

---

## 8. 앱스토어에 올리기 전 체크리스트

- [ ] 앱 이름/아이콘/스크린샷 (6.7", 6.5" 필수)
- [ ] 개인정보 처리방침 URL (사진은 기기 안에만 저장된다고 명시 — 실제로 서버 전송 없음)
- [ ] 연령 등급, 카테고리
- [ ] 가격: 무료 + 인앱결제(월 2,900원 / 평생 5,900원) 또는 유료 앱
- [ ] 심사 메모: "다이나믹 아일랜드/잠금화면에 사용자가 고른 사진과 퇴근 카운트다운을 표시합니다"
- [ ] 사용자가 올린 이미지의 저작권은 사용자 책임이라는 문구를 앱/스토어 설명에 넣기 (맹구 같은 캐릭터 이미지를 팔면 안 됨)

---

## 9. 다음 단계 (제가 이어서 붙여 드릴 수 있어요)

1. **실시간 지하철**: 서울 열린데이터광장 "실시간 지하철 도착 정보" API 키 발급 → 신길역(1호선) 도착 열차를 ContentState에 넣기
2. **홈화면 위젯**: 같은 App Group을 쓰는 WidgetKit 위젯 추가 (펫이 홈화면에 서 있기)
3. **움짤 여러 장**: 앱 화면에서 프레임 애니메이션 + 섬에는 대표 1장
4. **결제**: StoreKit 2로 구독/평생 소장 붙이기
5. **펫 꾸미기**: 모자·옷 아이템을 얹어서 꾸미는 기능 (재구매 요소)
