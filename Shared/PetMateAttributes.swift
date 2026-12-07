//
//  PetMateAttributes.swift
//  펫메이트 (PetMate)
//
//  앱(PetMateApp)과 위젯 확장(PetMateWidget)이 함께 쓰는 Live Activity 데이터 정의입니다.
//  이 파일을 두 타깃 모두에 포함시켜야 ActivityKit이 상태를 주고받을 수 있어요.
//  (project.yml에서 Shared 폴더를 두 타깃 sources에 모두 넣어 두었습니다.)
//

import Foundation
import ActivityKit

public struct PetMateAttributes: ActivityAttributes {

    /// Live Activity가 떠 있는 동안 변하지 않는 값입니다.
    public var id: String

    public init(id: String = UUID().uuidString) {
        self.id = id
    }

    /// 실시간으로 바뀌는 값입니다. 앱에서 update()로 갱신하면
    /// 다이나믹 아일랜드와 잠금화면이 즉시 다시 그려집니다.
    public struct ContentState: Codable, Hashable {

        /// 퇴근 시각. 다이나믹 아일랜드에서 이 시각까지 카운트다운합니다.
        public var offWorkDate: Date

        /// 펫 이름 (예: 맹구)
        public var petName: String

        /// 펫이 건네는 한마디
        public var statusMessage: String

        /// 지하철 표시 (기본값: 신길역 1호선 → 서울역)
        public var stationLabel: String

        /// 앱 그룹 컨테이너에 저장된 커스텀 펫 썸네일 파일명.
        /// nil이면 기본 펫(몽글이)을 그립니다.
        public var petImageFilename: String?

        public init(
            offWorkDate: Date,
            petName: String,
            statusMessage: String,
            stationLabel: String,
            petImageFilename: String? = nil
        ) {
            self.offWorkDate = offWorkDate
            self.petName = petName
            self.statusMessage = statusMessage
            self.stationLabel = stationLabel
            self.petImageFilename = petImageFilename
        }
    }
}
