//
//  ContentView.swift
//  펫메이트 (PetMate)
//
//  메인 화면: 펫 사진/움짤 고르기 · 퇴근 시간 · 지하철 표시 · 한마디를 정하고
//  다이나믹 아일랜드(잠금화면) Live Activity를 시작/갱신/종료합니다.
//

import SwiftUI
import PhotosUI
import ActivityKit

struct ContentView: View {

    @StateObject private var liveActivity = LiveActivityManager()

    // 앱을 껐다 켜도 유지되는 설정
    @AppStorage("petName") private var petName: String = "몽글이"
    @AppStorage("stationLabel") private var stationLabel: String = "신길역 1호선 → 서울역"
    @AppStorage("statusMessage") private var statusMessage: String = "퇴근까지 조금만 더 힘내자! 🍀"

    // 오늘의 퇴근 시각 (날짜 + 시간까지 직접 고를 수 있어요)
    @State private var offWorkDate: Date = ContentView.defaultOffWorkDate()

    // 앨범에서 고른 펫 사진
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var petThumbnail: UIImage?
    @State private var petAnimatedImage: UIImage?
    @State private var isLoadingPhoto = false
    @State private var photoError: String?

    @State private var showAlert = false

    var body: some View {
        NavigationStack {
            Form {
                headerSection
                petSection
                offWorkSection
                commuteSection
                messageSection
                controlSection

                if let photoError = photoError {
                    Section {
                        Text(photoError)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("펫메이트")
            .task {
                refreshPetImages()
                await liveActivity.syncWithRunningActivities()
            }
            .onChange(of: liveActivity.lastError) { newValue in
                showAlert = (newValue != nil)
            }
            .alert("알림", isPresented: $showAlert) {
                Button("확인", role: .cancel) { }
            } message: {
                Text(liveActivity.lastError ?? "")
            }
            .onOpenURL { _ in
                // petmate:// 로 앱을 열었을 때 (다이나믹 아일랜드를 탭한 경우)
            }
        }
    }

    // MARK: - 상단: 펫 + 다이나믹 아일랜드 미리보기

    private var headerSection: some View {
        Section {
            VStack(spacing: 14) {
                PetAvatarView(thumbnail: petThumbnail, animated: petAnimatedImage, size: 132)

                VStack(spacing: 2) {
                    Text(petName.isEmpty ? "내 펫" : petName)
                        .font(.title3.bold())
                    Text(subtitleText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                IslandPreview(
                    offWorkDate: offWorkDate,
                    thumbnail: petThumbnail,
                    stationLabel: stationLabel,
                    petName: petName.isEmpty ? "내 펫" : petName
                )
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
    }

    // MARK: - 펫 사진

    private var petSection: some View {
        Section {
            PhotosPicker(
                selection: $selectedPhotoItem,
                matching: .images,
                preferredItemEncoding: .current
            ) {
                HStack {
                    Label("사진 · 움짤(GIF) 고르기", systemImage: "photo.on.rectangle.angled")
                    Spacer()
                    if isLoadingPhoto {
                        ProgressView()
                    }
                }
            }
            .onChange(of: selectedPhotoItem) { newItem in
                guard let newItem = newItem else { return }
                loadPhoto(from: newItem)
            }

            if petThumbnail != nil || petAnimatedImage != nil {
                Button(role: .destructive) {
                    removeCustomPet()
                } label: {
                    Label("기본 펫(몽글이)으로 되돌리기", systemImage: "arrow.counterclockwise")
                }
            }

            TextField("펫 이름", text: $petName)
        } header: {
            Text("내 펫")
        } footer: {
            Text("앨범에서 강아지 · 고양이 · 최애 짤 · 움짤을 고르면 다이나믹 아일랜드에 그대로 나타나요. 다이나믹 아일랜드는 정지 이미지만 그릴 수 있어서, 움짤은 앱 화면에서만 움직이고 섬에는 첫 장이 보여요.")
        }
    }

    // MARK: - 퇴근 시간

    private var offWorkSection: some View {
        Section {
            DatePicker(
                "퇴근 시간",
                selection: $offWorkDate,
                displayedComponents: [.date, .hourAndMinute]
            )

            HStack {
                Text("퇴근까지")
                Spacer()
                Text(offWorkDate, style: .timer)
                    .monospacedDigit()
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.teal)
            }

            Menu {
                Button("30초 뒤 (테스트)") { setOffWork(secondsFromNow: 30) }
                Button("1분 뒤 (테스트)") { setOffWork(secondsFromNow: 60) }
                Button("1시간 뒤") { setOffWork(secondsFromNow: 3600) }
                Divider()
                Button("오늘 18:00") { setOffWork(hour: 18) }
            } label: {
                Label("빠른 설정", systemImage: "clock.arrow.circlepath")
            }
        } header: {
            Text("퇴근 시간")
        } footer: {
            Text("카운트다운은 초 단위로 실시간으로 줄어들어요. 이미 지난 시간을 고르면 +로 표시됩니다.")
        }
    }

    // MARK: - 지하철

    private var commuteSection: some View {
        Section {
            TextField("신길역 1호선 → 서울역", text: $stationLabel)
                .textInputAutocapitalization(.never)
        } header: {
            Text("지하철")
        } footer: {
            Text("지금은 표시용 문구예요. 다음 단계에서 서울 열린데이터광장 API를 붙이면 실제 도착 시간이 나옵니다. (CLOUD_MAC_GUIDE.md 참고)")
        }
    }

    // MARK: - 한마디

    private var messageSection: some View {
        Section {
            TextField("펫이 건넬 한마디", text: $statusMessage, axis: .vertical)
                .lineLimit(1...3)
        } header: {
            Text("한마디")
        }
    }

    // MARK: - 시작 / 업데이트 / 종료

    private var controlSection: some View {
        Section {
            if liveActivity.isRunning {
                Button {
                    let state = currentState()
                    Task { await liveActivity.update(with: state) }
                } label: {
                    Label("다이나믹 아일랜드 업데이트", systemImage: "arrow.triangle.2.circlepath")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)

                Button(role: .destructive) {
                    Task { await liveActivity.end() }
                } label: {
                    Label("종료", systemImage: "stop.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            } else {
                Button {
                    let state = currentState()
                    Task { await liveActivity.start(with: state) }
                } label: {
                    Label("다이나믹 아일랜드 시작", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)
            }

            if !liveActivity.areActivitiesEnabled {
                Label("설정 > 펫메이트 > 실시간 현황을 켜야 보여요", systemImage: "exclamationmark.triangle")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }

            Text(liveActivity.isRunning ? "지금 다이나믹 아일랜드가 떠 있어요." : "아직 시작하지 않았어요.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        } header: {
            Text("실시간 현황 (Live Activity)")
        } footer: {
            Text("아이폰 14 Pro 이상은 화면 위쪽 다이나믹 아일랜드에, 모든 아이폰은 잠금화면에 표시돼요. 시작한 뒤 앱을 닫아도 계속 보입니다. 아이폰은 실시간 현황을 최대 8시간까지만 유지하니, 하루 종일 쓰려면 점심때 한 번 다시 시작해 주세요.")
        }
    }

    // MARK: - 동작

    private func currentState() -> PetMateAttributes.ContentState {
        PetMateAttributes.ContentState(
            offWorkDate: offWorkDate,
            petName: trimmed(petName, fallback: "몽글이"),
            statusMessage: trimmed(statusMessage, fallback: "오늘도 수고했어요!"),
            stationLabel: trimmed(stationLabel, fallback: "신길역 1호선 → 서울역"),
            petImageFilename: PetImageStore.hasThumbnail ? PetImageStore.thumbnailFilename : nil
        )
    }

    private func loadPhoto(from item: PhotosPickerItem) {
        isLoadingPhoto = true
        photoError = nil

        Task { @MainActor in
            defer { isLoadingPhoto = false }
            do {
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    photoError = "사진을 읽지 못했어요. 다른 사진으로 다시 시도해 주세요."
                    return
                }
                guard PetImageStore.savePet(data: data) != nil else {
                    photoError = "이미지를 저장하지 못했어요. 앱 그룹(App Group) 권한을 확인해 주세요."
                    return
                }
                refreshPetImages()

                if liveActivity.isRunning {
                    await liveActivity.refreshImage(filename: PetImageStore.thumbnailFilename)
                }
            } catch {
                photoError = "사진을 불러오는 중 문제가 생겼어요: \(error.localizedDescription)"
            }
        }
    }

    private func refreshPetImages() {
        petThumbnail = PetImageStore.thumbnailImage()
        petAnimatedImage = PetImageStore.animatedImage()
    }

    private func removeCustomPet() {
        PetImageStore.clear()
        petThumbnail = nil
        petAnimatedImage = nil
        selectedPhotoItem = nil

        if liveActivity.isRunning {
            let state = currentState()
            Task { await liveActivity.update(with: state) }
        }
    }

    private var subtitleText: String {
        if petAnimatedImage != nil { return "움짤 펫 · 앱에서 움직여요" }
        if petThumbnail != nil { return "내 사진으로 만든 펫" }
        return "기본 펫 · 몽글이"
    }

    private func setOffWork(secondsFromNow: TimeInterval) {
        offWorkDate = Date().addingTimeInterval(secondsFromNow)
    }

    private func setOffWork(hour: Int) {
        let calendar = Calendar.current
        let now = Date()
        guard let today = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: now) else {
            offWorkDate = now.addingTimeInterval(3600)
            return
        }
        offWorkDate = today > now ? today : (calendar.date(byAdding: .day, value: 1, to: today) ?? today)
    }

    private func trimmed(_ value: String, fallback: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }

    // MARK: - 기본값

    /// 오늘 18:00 (이미 지났으면 내일 18:00)
    static func defaultOffWorkDate() -> Date {
        let calendar = Calendar.current
        let now = Date()
        guard let today = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: now) else {
            return now.addingTimeInterval(3600)
        }
        return today > now ? today : (calendar.date(byAdding: .day, value: 1, to: today) ?? today)
    }
}
