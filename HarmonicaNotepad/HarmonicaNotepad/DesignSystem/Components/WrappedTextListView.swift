//
//  WrappedTextListView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.03.2026.
//

import SwiftUI

struct WrappedTextListView: View {
    struct Item {
        let text: String
        let action: Action
    }

    // MARK: - Properties
    private let _items: [Item]
    private let _rowsCount: Int
    private let _rowSpacing: CGFloat
    private let _elementSpacing: CGFloat
    private let _itemProps: WrappedTextListItemViewProps

    // MARK: - Init
    init(
        items: [Item],
        itemProps: WrappedTextListItemViewProps,
        rowsCount: Int = 3,
        minimumRowCount: Int = 3,
        rowSpacing: CGFloat = 8,
        elementSpacing: CGFloat = 8
    ) {
        let minimumRowCount = min(items.count, minimumRowCount)
        _items = items
        _itemProps = itemProps
        _rowsCount = max(rowsCount, minimumRowCount)
        _rowSpacing = rowSpacing
        _elementSpacing = elementSpacing
    }

    public var body: some View {
        HorizontalGeometryReader { width in
            VStack(alignment: .leading, spacing: _rowSpacing) {
                ForEach(_calculateRows(for: _items, in: width), id: \.self) { row in
                    _rowView(row)
                }
            }
        }
    }

    // MARK: - Private
    private func _rowView(_ row: [Int]) -> some View {
        HStack(spacing: _elementSpacing) {
            ForEach(row, id: \.self) { index in
                let item = _items[index]
                WrappedTextListItemView(
                    item: item,
                    props: _itemProps
                )
                .id(item.text)
            }
            Spacer()
        }
    }

    private func _calculateRows(for items: [Item], in availableWidth: CGFloat) -> [[Int]] {
        var rows: [[Int]] = [[]]
        var currentRow = 0
        var currentWidth: CGFloat = 0

        let label = UILabel()
        label.font = _itemProps.font.uiFont

        for (index, item) in items.enumerated() {
            label.text = item.text
            var phraseWidth = label.intrinsicContentSize.width
                + _elementSpacing * 2
                + _itemProps.insets.leading * 2
            phraseWidth = min(phraseWidth, availableWidth)

            if currentWidth + phraseWidth > availableWidth {
                if currentRow >= (_rowsCount - 1) { break }
                currentRow += 1
                rows.append([])
                currentWidth = 0
            }

            rows[currentRow].append(index)
            currentWidth += phraseWidth
        }

        return rows
    }
}
