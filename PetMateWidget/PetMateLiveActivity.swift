//
//  PetMateLiveActivity.swift
//  PetMateWidget
//
//  다이나믹 아일랜드(compactLeading / compactTrailing / minimal / expanded)와
//  잠금화면 배너를 그립니다. 카운트다운은 Text(..., style: .timer)라서
//  앱이 꺼져 있어도 초 단위로 실시간으로 줄어듭니다.
//

import ActivityKit
import WidgetKit
import SwiftUI
import UIKit

struct PetMateLiveActivity: Widget {

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PetMateAttributes.self) { context in

            // ── 잠금화면 배너 ─────────────────────────────
            LockScreenLiveActivityView(context: context)
                .activityBackgroundTint(Color(red: 0.08, green: 0.09, blue: 0.11))
                .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in

            DynamicIsland {

                // 왼쪽: 펫 썸네일
                DynamicIslandExpandedRegion(.leading) {
                    PetThumbnail(filename: context.state.petImageFilename, size: 44)
                        .padding(.leading, 2)
                }

                // 오른쪽: 퇴근까지 남은 시간
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("퇴근까지")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(context.state.offWorkDate, style: .timer)
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                    }
                    .padding(.trailing, 2)
                }

                // 가운데: 펫 이름 + 한마디
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 1) {
                        Text(context.state.petName)
                            .font(.headline)
                            .lineLimit(1)
                        Text(context.state.statusMessage)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                // 아래: 지하철 표시
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 4) {
                        Image(systemName: "tram.fill")
                        Text(context.state.stationLabel)
                            .lineLimit(1)
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }

            } compactLeading: {

                PetThumbnail(filename: context.state.petImageFilename, size: 22)

            } compactTrailing: {

                Text(context.state.offWorkDate, style: .timer)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .frame(maxWidth: 60)

            } minimal: {

                PetThumbnail(filename: context.state.petImageFilename, size: 20)

            }
            .widgetURL(URL(string: "petmate://open"))
            .keylineTint(Color.teal)
        }
    }
}

// MARK: - 잠금화면 배너

struct LockScreenLiveActivityView: View {
    let context: ActivityViewContext<PetMateAttributes>

    var body: some View {
        HStack(spacing: 12) {
            PetThumbnail(filename: context.state.petImageFilename, size: 52)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(context.state.petName)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("·")
                        .foregroundStyle(.white.opacity(0.4))
                    Text(context.state.stationLabel)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(1)
                }

                Text(context.state.statusMessage)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Image(systemName: "deskclock")
                    Text("퇴근까지")
                    Text(context.state.offWorkDate, style: .timer)
                        .monospacedDigit()
                        .fontWeight(.bold)
                }
                .font(.caption2)
                .foregroundStyle(Color.teal)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
    }
}

// MARK: - 펫 썸네일

/// 앱이 App Group 컨테이너에 저장한 커스텀 펫 이미지를 읽어 옵니다.
/// 저장된 사진이 없으면 발바닥으로 대신합니다.
struct PetThumbnail: View {
    let filename: String?
    var size: CGFloat = 24

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.15))

            if let image = loadedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Text("🐾")
                    .font(.system(size: size * 0.55))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
    }

    private var loadedImage: UIImage? {
        guard let filename = filename,
              let url = PetImageStore.fileURL(named: filename) else {
            return nil
        }
        return UIImage(contentsOfFile: url.path)
    }
}
