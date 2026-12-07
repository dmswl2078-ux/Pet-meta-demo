//
//  PetViews.swift
//  펫메이트 (PetMate)
//
//  기본 펫(몽글이) 벡터 마스코트, 커스텀 사진/움짤 표시,
//  다이나믹 아일랜드 미리보기 카드가 들어 있습니다.
//

import SwiftUI
import UIKit

// MARK: - 기본 펫 "몽글이"

/// 커스텀 사진을 고르기 전에 보여주는 오리지널 마스코트.
/// 저작권 걱정 없는 도형 캐릭터라 앱스토어에 그대로 올려도 됩니다.
struct PetMascotView: View {
    var size: CGFloat = 120

    var body: some View {
        ZStack {
            // 몸통
            RoundedRectangle(cornerRadius: size * 0.44, style: .continuous)
                .fill(Color(red: 1.00, green: 0.97, blue: 0.90))
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.44, style: .continuous)
                        .stroke(Color(red: 0.16, green: 0.13, blue: 0.11), lineWidth: size * 0.035)
                )
                .frame(width: size * 0.92, height: size * 0.86)

            // 볼
            HStack(spacing: size * 0.28) {
                cheek
                cheek
            }
            .offset(y: size * 0.11)

            // 눈 + 입
            VStack(spacing: size * 0.03) {
                HStack(spacing: size * 0.18) {
                    eye
                    eye
                }
                SmileShape()
                    .stroke(
                        Color(red: 0.16, green: 0.13, blue: 0.11),
                        style: StrokeStyle(lineWidth: size * 0.03, lineCap: .round)
                    )
                    .frame(width: size * 0.18, height: size * 0.10)
            }
            .offset(y: -size * 0.04)
        }
        .frame(width: size, height: size)
    }

    private var eye: some View {
        Circle()
            .fill(Color(red: 0.10, green: 0.09, blue: 0.08))
            .frame(width: size * 0.12, height: size * 0.12)
            .overlay(
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: size * 0.045, height: size * 0.045)
                    .offset(x: -size * 0.02, y: -size * 0.02)
            )
    }

    private var cheek: some View {
        Ellipse()
            .fill(Color(red: 1.00, green: 0.62, blue: 0.62).opacity(0.55))
            .frame(width: size * 0.15, height: size * 0.09)
    }
}

struct SmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.6)
        )
        return path
    }
}

// MARK: - 앨범에서 고른 사진 / 움짤

/// 원형으로 잘라 보여주는 펫 이미지.
/// - 움짤(GIF)이면 앱 화면에서는 실제로 움직이고,
///   다이나믹 아일랜드/잠금화면에는 첫 장(정지 이미지)이 나갑니다.
struct PetAvatarView: View {
    var thumbnail: UIImage?
    var animated: UIImage?
    var size: CGFloat = 132

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.97, green: 0.94, blue: 0.87))

            if let animated = animated {
                AnimatedImageView(image: animated)
                    .frame(width: size, height: size)
            } else if let thumbnail = thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
            } else {
                PetMascotView(size: size * 0.78)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.black.opacity(0.08), lineWidth: 2))
    }
}

/// UIImageView의 애니메이션 기능을 SwiftUI에서 쓰기 위한 얇은 래퍼.
struct AnimatedImageView: UIViewRepresentable {
    let image: UIImage

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .clear
        imageView.image = image
        imageView.startAnimating()
        return imageView
    }

    func updateUIView(_ imageView: UIImageView, context: Context) {
        if imageView.image !== image {
            imageView.image = image
            imageView.startAnimating()
        }
    }
}

// MARK: - 다이나믹 아일랜드 미리보기

/// 다이나믹 아일랜드가 없는 아이폰(예: SE, 일반 14/15)에서도
/// "느낌"을 확인할 수 있도록 앱 안에 그려 보는 미리보기입니다.
/// 실제 다이나믹 아일랜드와 똑같지는 않습니다.
struct IslandPreview: View {
    var offWorkDate: Date
    var thumbnail: UIImage?
    var stationLabel: String
    var petName: String

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 10) {
                previewPet
                    .frame(width: 26, height: 26)
                    .clipShape(Circle())

                Text(offWorkDate, style: .timer)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color.black))

            Text("\(petName) · \(stationLabel)")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    @ViewBuilder
    private var previewPet: some View {
        if let thumbnail = thumbnail {
            Image(uiImage: thumbnail)
                .resizable()
                .scaledToFill()
        } else {
            Circle()
                .fill(Color(red: 1.00, green: 0.97, blue: 0.90))
                .overlay(
                    Text("🐾")
                        .font(.system(size: 13))
                )
        }
    }
}
