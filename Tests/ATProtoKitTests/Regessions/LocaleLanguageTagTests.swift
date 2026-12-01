//
//  LocaleLanguageTagTests.swift
//  ATProtoKit
//
//  Created by Keisuke Chinone on 2026-11-30.
//

import Foundation
import Testing
@testable import ATProtoKit

extension RegressionTests {

    @Suite("Locale Language Tag Tests")
    struct LocaleLanguageTagTests {

        @Test("Locales are formatted as BCP 47 language tags", arguments: [
            ("ja_JP", "ja-JP"),
            ("en_US", "en-US"),
            ("en_US@rg=jpzzzz", "en-US-u-rg-jpzzzz")
        ])
        func localesAreFormattedAsBCP47LanguageTags(identifier: String, expectedTag: String) {
            let locale = Locale(identifier: identifier)

            #expect(CustomLocaleFormatter.shared.string(from: locale) == expectedTag)
        }
    }
}
