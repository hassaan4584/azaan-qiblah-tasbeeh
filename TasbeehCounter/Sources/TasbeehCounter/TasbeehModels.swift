//
//  TasbeehModels.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation

public struct TasbeehConfiguration: Sendable {
    public let navigationTitle: String
    public let storageFileName: String
    public let commonTasbeehs: [TasbeehTemplate]

    public init(
        navigationTitle: String = "Tasbeeh",
        storageFileName: String = "tasbeehs.json",
        commonTasbeehs: [TasbeehTemplate] = TasbeehTemplate.defaultTemplates
    ) {
        self.navigationTitle = navigationTitle
        self.storageFileName = storageFileName
        self.commonTasbeehs = commonTasbeehs
    }
}

public struct TasbeehTemplate: Identifiable, Codable, Equatable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let defaultMaxCount: Int?

    public init(id: String, title: String, defaultMaxCount: Int? = 33) {
        self.id = id
        self.title = title
        self.defaultMaxCount = TasbeehProgress.clampedMaxCount(defaultMaxCount)
    }

    public static let defaultTemplates: [TasbeehTemplate] = [
        TasbeehTemplate(id: "subhanallah", title: "SubhanAllah", defaultMaxCount: 33),
        TasbeehTemplate(id: "alhamdulillah", title: "Alhamdulillah", defaultMaxCount: 33),
        TasbeehTemplate(id: "allahu-akbar", title: "Allahu Akbar", defaultMaxCount: 34),
        TasbeehTemplate(id: "la-ilaha-illallah", title: "La ilaha illallah", defaultMaxCount: 100),
        TasbeehTemplate(id: "astaghfirullah", title: "Astaghfirullah", defaultMaxCount: 100),
        TasbeehTemplate(id: "salawat", title: "Salawat", defaultMaxCount: 100)
    ]
}

public struct TasbeehItem: Identifiable, Codable, Equatable, Hashable, Sendable {
    public let id: UUID
    public var title: String
    public var count: Int
    public var maxCount: Int?
    public var isCustom: Bool
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        title: String,
        count: Int = 0,
        maxCount: Int? = nil,
        isCustom: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.count = max(0, count)
        self.maxCount = TasbeehProgress.clampedMaxCount(maxCount)
        self.isCustom = isCustom
        self.createdAt = createdAt
    }

    public var progressFraction: Double? {
        TasbeehProgress.fraction(count: count, maxCount: maxCount)
    }
}

public enum TasbeehProgress {
    public static func clampedMaxCount(_ value: Int?) -> Int? {
        guard let value, value > 0 else {
            return nil
        }

        return min(value, 1_000)
    }

    public static func fraction(count: Int, maxCount: Int?) -> Double? {
        guard let maxCount = clampedMaxCount(maxCount) else {
            return nil
        }

        return min(Double(max(0, count)) / Double(maxCount), 1.0)
    }
}
