//
//  SongToolbarContent.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 23.03.2026.
//

import SwiftUI

struct SongToolbarContent: ToolbarContent {
    // MARK: - Properties
    let isApplyButtonVisible: Bool
    let onCloseTap: Action
    let onDeleteTap: Action
    let onListsTap: Action
    let onSaveTap: Action

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(action: onCloseTap) {
                Image(systemName: "xmark")
                    .font(FontToken.body2.value)
                    .foregroundStyle(Theme.colors.text.secondary.color)
            }
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button(action: onDeleteTap) {
                Image(systemName: "trash")
                    .font(FontToken.body2.value)
                    .foregroundStyle(Theme.colors.text.secondary.color)
            }
        }

        ToolbarItem(placement: .topBarTrailing) {
            _listsAndSaveButtonsView()
        }
    }

    // MARK: - Private
    private var _itemsInsets: CGFloat { isApplyButtonVisible ? 4 : 0 }

    private func _listsAndSaveButtonsView() -> some View {
        HStack(alignment: .center, spacing: _itemsInsets) {
            Button(action: onListsTap) {
                Image(systemName: "heart")
                    .font(FontToken.body1.value)
                    .foregroundStyle(Theme.colors.text.secondary.color)
            }
            .padding(.leading, _itemsInsets)

            if isApplyButtonVisible {
                Button(action: onSaveTap) {
                    Image(systemName: "checkmark")
                        .font(FontToken.body1.value)
                        .foregroundStyle(Theme.colors.text.secondary.color)
                }
                .padding(.trailing, _itemsInsets)
            }
        }
    }
}
