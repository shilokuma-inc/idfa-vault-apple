//
//  AppCopyright.swift
//  IDFAVault
//
//  このアプリの著作権表示。設定のいちばん下に出す。
//

import Foundation

enum AppCopyright {
    /// 著作権表示（年と名義）。App Store の著作権表示（AppStore/metadata/shared.json の copyright）と同じにする
    static let notice = "© 2026 Takumi Muraishi"

    /// 画面に出す形。どの言語でも訳さない
    static let allRightsReserved = "\(notice). All rights reserved."
}
