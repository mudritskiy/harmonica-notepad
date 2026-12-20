//
//  ChipsProps.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

public struct ChipsProps: Hashable {
    // MARK: - Properties
    let title: String
    let count: Int?
    let isAccessoryVisible: Bool
    let isActive: Bool
    let onTap: Action

    // MARK: - Init
    public init(
        title: String,
        count: Int? = nil,
        isActive: Bool = false,
        isAccessoryVisible: Bool = false,
        onTap: @escaping Action
    ) {
        self.title = title
        self.count = count
        self.isActive = isActive
        self.isAccessoryVisible = isAccessoryVisible
        self.onTap = onTap
    }

    // MARK: - Hashable
    public static func == (lhs: ChipsProps, rhs: ChipsProps) -> Bool {
        lhs.title == rhs.title
            && lhs.count == rhs.count
            && lhs.isActive == rhs.isActive
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(title)
    }
}
