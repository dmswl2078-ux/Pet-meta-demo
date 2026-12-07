//
//  LiveActivityManager.swift
//  펫메이트 (PetMate)
//
//  ActivityKit(다이나믹 아일랜드 · 잠금화면 실시간 현황)을 시작/갱신/종료합니다.
//

import Foundation
import ActivityKit

@MainActor
final class LiveActivityManager: ObservableObject {

    /// 지금 살아 있는 Live Activity의 id (없으면 nil)
    @Published private(set) var activityID: String?

    /// 화면에서 "시작 / 업데이트 / 종료" 버튼을 고르는 기준
    @Published private(set) var isRunning: Bool = false

    /// 시작에 실패했을 때 보여줄 메시지
    @Published var lastError: String?

    nonisolated init() {}

    /// 시스템 설정에서 Live Activity가 허용되어 있는지
    var areActivitiesEnabled: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    /// 앱을 다시 켰을 때, 이전에 켜 둔 Live Activity가 아직 살아 있으면 이어서 관리합니다.
    func syncWithRunningActivities() async {
        if let existing = currentActivity {
            activityID = existing.id
            isRunning = true
        } else {
            activityID = nil
            isRunning = false
        }
    }

    // MARK: - 시작 / 갱신 / 종료

    func start(with state: PetMateAttributes.ContentState) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            lastError = "아이폰 '설정 > 펫메이트 > 실시간 현황(Live Activities)'이 꺼져 있어요. 켜고 다시 시도해 주세요."
            return
        }

        // 같은 앱의 Live Activity는 한 번에 하나만 유지합니다.
        await endAll()

        do {
            let attributes = PetMateAttributes(id: UUID().uuidString)
            let content = ActivityContent(state: state, staleDate: nil)
            let activity = try Activity<PetMateAttributes>.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            activityID = activity.id
            isRunning = true
            lastError = nil
        } catch {
            activityID = nil
            isRunning = false
            lastError = "다이나믹 아일랜드를 시작하지 못했어요: \(error.localizedDescription)"
        }
    }

    func update(with state: PetMateAttributes.ContentState) async {
        guard let activity = currentActivity else {
            await start(with: state)
            return
        }
        let content = ActivityContent(state: state, staleDate: nil)
        await activity.update(content)
        lastError = nil
    }

    /// 펫 사진을 새로 고른 직후, 떠 있는 다이나믹 아일랜드의 썸네일만 바꿉니다.
    func refreshImage(filename: String) async {
        guard let activity = currentActivity else { return }
        var state = activity.content.state
        state.petImageFilename = filename
        await activity.update(ActivityContent(state: state, staleDate: nil))
    }

    func end() async {
        await endAll()
        activityID = nil
        isRunning = false
    }

    // MARK: - 내부

    private var currentActivity: Activity<PetMateAttributes>? {
        if let id = activityID,
           let match = Activity<PetMateAttributes>.activities.first(where: { $0.id == id }) {
            return match
        }
        return Activity<PetMateAttributes>.activities.first
    }

    private func endAll() async {
        for activity in Activity<PetMateAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
