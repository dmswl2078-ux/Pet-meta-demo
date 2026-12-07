//
//  PetMateWidgetBundle.swift
//  PetMateWidget
//
//  위젯 확장 진입점. 지금은 Live Activity(다이나믹 아일랜드 · 잠금화면) 하나만 담고 있고,
//  나중에 홈화면 위젯을 추가하면 여기에 함께 넣으면 됩니다.
//
//  ⚠️ 이 타깃의 Info.plist 에는
//     NSExtension > NSExtensionPointIdentifier = com.apple.widgetkit-extension
//     이 반드시 들어 있어야 합니다.
//

import WidgetKit
import SwiftUI

@main
struct PetMateWidgetBundle: WidgetBundle {
    var body: some Widget {
        PetMateLiveActivity()
    }
}
