//
//  AutoSizingBottomSheetModifier.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 17.03.2026.
//

import SwiftUI

struct AutoSizingBottomSheetModifier<SheetContent: View>: ViewModifier {
    // MARK: - Properties
    @State private var _adaptiveHeight: CGFloat = 0
    @Binding var isPresented: Bool
    private let _props: AutoSizingBottomSheetProps
    private let _sheetContent: SheetContent

    // MARK: - Init
    init(
        isPresented: Binding<Bool>,
        props: AutoSizingBottomSheetProps,
        @ViewBuilder _ sheetContent: () -> SheetContent
    ) {
        _isPresented = isPresented
        _props = props
        _sheetContent = sheetContent()
    }

    func body(content: Content) -> some View {
        ZStack {
            _contentBackgroundView(content: content)
            if isPresented {
                _backgroundBlurView
                    .transition(
                        .opacity.animation(
                            .easeInOut(duration: 0.1)
                        )
                    )
            }
        }
        .sheet(isPresented: $isPresented) {
            _contentWrapperView
                .presentationDetents([.height(_adaptiveHeight)])
                .presentationDragIndicator(_props.dragIndicatorVisibility)
                .presentationBackground(_props.backgroundColor.color)
                .presentationCornerRadius(_props.cornerRadius)
        }
        .animation(.easeInOut(duration: 0.1), value: isPresented)
        .id(_adaptiveHeight)
    }

    // MARK: - Private
    private func _contentBackgroundView(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                _contentWrapperView
                    .background {
                        GeometryReader { proxy in
                            Color.clear
                                .task(id: proxy.size.height) {
                                    _adaptiveHeight = proxy.size.height
                                }
                        }
                    }
                    .hidden()
            }
    }

    private var _backgroundBlurView: some View {
        Color.black
            .opacity(0.3)
            .blur(radius: 0)
            .ignoresSafeArea()
    }

    private var _contentWrapperView: some View {
        AutoSizingBottomSheetWrapper(props: _props) {
            _sheetContent
        }
    }
}

// MARK: - View
extension View {
    func autoSizingBottomSheet<Content: View>(
        isPresented: Binding<Bool>,
        props: AutoSizingBottomSheetProps,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(
            AutoSizingBottomSheetModifier(
                isPresented: isPresented,
                props: props,
                content
            )
        )
    }
}

// MARK: - AutoSizingBottomSheetWrapper
private struct AutoSizingBottomSheetWrapper<Content: View>: View {
    // MARK: - Properties
    private let _props: AutoSizingBottomSheetProps
    @ViewBuilder private let _content: () -> Content

    // MARK: - Init
    init(
        props: AutoSizingBottomSheetProps,
        content: @escaping () -> Content
    ) {
        _props = props
        _content = content
    }

    var body: some View {
        VStack(alignment: .center, spacing: .zero) {
            if !_props.title.isEmpty {
                _navigationBar
                    .padding(.vertical, 16)
                    .padding(.top, 4)
                CustomDivider
                    .horizontal()
            }
            _content()
        }
        .frame(maxWidth: .infinity)
        .background(_props.backgroundColor.color)
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Private
    private var _navigationBar: some View {
        Text(_props.title)
            .font(_props.titleFont.value)
            .foregroundStyle(_props.titleColor.color)
    }
}
