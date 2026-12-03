//
//  AppCopyrightTests.swift
//  IDFAVaultTests
//

import Foundation
@testable import IDFAVault
import Testing

struct AppCopyrightTests {
    /// App Store の著作権表示（リポジトリの AppStore/metadata/shared.json）。
    /// サンドボックスの中など、テストからリポジトリのファイルを読めない環境では nil
    nonisolated private static let sharedMetadata: Data? = {
        let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try? Data(contentsOf: repository.appendingPathComponent("AppStore/metadata/shared.json"))
    }()

    /// アプリ内の著作権表示は、App Store の著作権表示と同じ文字にする
    @Test(.enabled(if: sharedMetadata != nil, "リポジトリの shared.json を読めない環境では確かめない"))
    func noticeMatchesAppStoreMetadata() throws {
        let data = try #require(Self.sharedMetadata)
        let metadata = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(metadata["copyright"] as? String == AppCopyright.notice)
    }

    /// 画面に出す形は、どの言語でも同じ英語の定型句にする
    @Test
    func allRightsReservedIsNotLocalized() {
        #expect(AppCopyright.allRightsReserved == "© 2026 Takumi Muraishi. All rights reserved.")
    }
}
