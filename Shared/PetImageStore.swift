//
//  PetImageStore.swift
//  펫메이트 (PetMate)
//
//  사용자가 앨범에서 고른 펫 사진/GIF를 App Group 컨테이너에 저장하고 불러옵니다.
//  앱이 저장한 이미지를 위젯 확장(다이나믹 아일랜드)이 그대로 읽어서 보여주기 때문에
//  두 타깃이 같은 App Group(group.com.gyumi.petmate)을 공유해야 합니다.
//

import Foundation
import UIKit
import ImageIO

public enum PetImageStore {

    /// 앱과 위젯이 함께 쓰는 App Group ID.
    /// PetMateApp.entitlements / PetMateWidget.entitlements 와 반드시 같아야 합니다.
    public static let appGroupID = "group.com.gyumi.petmate"

    /// 다이나믹 아일랜드/잠금화면이 읽는 작은 썸네일 파일명 (항상 같은 이름)
    public static let thumbnailFilename = "pet_thumbnail.png"

    /// 원본 파일(움짤 GIF 포함)의 이름 앞자리. 확장자는 저장할 때 붙습니다.
    private static let originalBaseName = "pet_original"

    // MARK: - 경로

    /// App Group 공유 컨테이너. 서명/권한이 맞지 않으면 nil이 됩니다.
    public static var sharedContainerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
    }

    public static func fileURL(named filename: String) -> URL? {
        sharedContainerURL?.appendingPathComponent(filename, isDirectory: false)
    }

    public static var hasThumbnail: Bool {
        guard let url = fileURL(named: thumbnailFilename) else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }

    // MARK: - 저장

    /// 앨범에서 받은 원본 데이터(사진 또는 GIF)를 저장하고 썸네일 파일명을 돌려줍니다.
    /// - Returns: 저장된 썸네일 파일명(성공) 또는 nil(실패)
    @discardableResult
    public static func savePet(data: Data) -> String? {
        guard let container = sharedContainerURL else { return nil }
        guard let image = UIImage(data: data) else { return nil }

        // 1) 원본 저장 (움짤이면 앱 화면에서 애니메이션으로 재생)
        let fileExtension = detectedExtension(for: data)
        let originalURL = container.appendingPathComponent("\(originalBaseName).\(fileExtension)")

        // 이전에 저장된 다른 확장자의 원본은 정리
        if let names = try? FileManager.default.contentsOfDirectory(atPath: container.path) {
            for name in names where name.hasPrefix(originalBaseName + ".") {
                if name != originalURL.lastPathComponent {
                    try? FileManager.default.removeItem(at: container.appendingPathComponent(name))
                }
            }
        }

        do {
            try data.write(to: originalURL, options: .atomic)
        } catch {
            return nil
        }

        // 2) 위젯이 읽을 썸네일(PNG) 저장 - Live Activity는 정지 이미지만 그릴 수 있습니다.
        guard let thumbnail = makeThumbnail(from: image, maxPixel: 512),
              let pngData = thumbnail.pngData(),
              let thumbnailURL = fileURL(named: thumbnailFilename) else {
            return nil
        }

        do {
            try pngData.write(to: thumbnailURL, options: .atomic)
        } catch {
            return nil
        }

        return thumbnailFilename
    }

    // MARK: - 불러오기

    public static func thumbnailImage() -> UIImage? {
        guard let url = fileURL(named: thumbnailFilename) else { return nil }
        return UIImage(contentsOfFile: url.path)
    }

    /// 저장해 둔 원본 데이터 (GIF 재생용)
    public static func originalData() -> Data? {
        guard let container = sharedContainerURL,
              let names = try? FileManager.default.contentsOfDirectory(atPath: container.path),
              let name = names.first(where: { $0.hasPrefix(originalBaseName + ".") }) else {
            return nil
        }
        return try? Data(contentsOf: container.appendingPathComponent(name))
    }

    /// 저장해 둔 원본이 움짤(GIF)이면 애니메이션 UIImage로 돌려줍니다.
    /// 한 장짜리 사진이면 nil.
    public static func animatedImage() -> UIImage? {
        guard let data = originalData() else { return nil }
        return animatedImage(from: data)
    }

    public static func animatedImage(from data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let frameCount = CGImageSourceGetCount(source)
        guard frameCount > 1 else { return nil }

        var frames: [UIImage] = []
        var totalDuration: Double = 0

        for index in 0..<frameCount {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            frames.append(UIImage(cgImage: cgImage))
            totalDuration += frameDuration(source: source, index: index)
        }

        guard !frames.isEmpty else { return nil }
        if totalDuration <= 0 {
            totalDuration = Double(frames.count) * 0.1
        }
        return UIImage.animatedImage(with: frames, duration: totalDuration)
    }

    // MARK: - 초기화

    public static func clear() {
        guard let container = sharedContainerURL else { return }
        if let names = try? FileManager.default.contentsOfDirectory(atPath: container.path) {
            for name in names where name.hasPrefix(originalBaseName + ".") || name == thumbnailFilename {
                try? FileManager.default.removeItem(at: container.appendingPathComponent(name))
            }
        }
    }

    // MARK: - 내부 도우미

    private static func detectedExtension(for data: Data) -> String {
        let bytes = [UInt8](data.prefix(8))
        if bytes.count >= 4 {
            if bytes[0] == 0x47, bytes[1] == 0x49, bytes[2] == 0x46 { return "gif" }     // GIF8
            if bytes[0] == 0x89, bytes[1] == 0x50, bytes[2] == 0x4E, bytes[3] == 0x47 { return "png" }
            if bytes[0] == 0xFF, bytes[1] == 0xD8 { return "jpg" }
        }
        return "img"
    }

    private static func frameDuration(source: CGImageSource, index: Int) -> Double {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
              let gifProperties = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any] else {
            return 0.1
        }
        if let unclamped = gifProperties[kCGImagePropertyGIFUnclampedDelayTime] as? Double, unclamped > 0 {
            return unclamped
        }
        if let clamped = gifProperties[kCGImagePropertyGIFDelayTime] as? Double, clamped > 0 {
            return clamped
        }
        return 0.1
    }

    private static func makeThumbnail(from image: UIImage, maxPixel: CGFloat) -> UIImage? {
        let sourceSize = image.size
        guard sourceSize.width > 0, sourceSize.height > 0 else { return nil }

        let longest = max(sourceSize.width, sourceSize.height)
        let scale = min(1.0, maxPixel / longest)
        let targetSize = CGSize(
            width: max(1, (sourceSize.width * scale).rounded()),
            height: max(1, (sourceSize.height * scale).rounded())
        )

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = false

        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
