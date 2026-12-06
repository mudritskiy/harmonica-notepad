//
//  HarmonicaNotepadApp.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 11.07.2024.
//

import SwiftUI

@main
struct HarmonicaNotepadApp: App {
    // MARK: - Properties
    @Bindable private var _appNavigation = AppNavigationModel()
    @State private var _layoutConfig = HarmonicaLayoutConfiguration()
    @State private var _contentTabsViewModel: ContentTabsViewModel

    @UIApplicationDelegateAdaptor(AppDelegate.self) private var _appDelegate

    // MARK: - Init
    init() {
        __contentTabsViewModel = State(initialValue: ContentTabsViewModel(dependencies: .live))
    }

    var body: some Scene {
        WindowGroup {
            ContentTabsView(viewModel: _contentTabsViewModel)
                .environment(_appNavigation)
                .environment(_layoutConfig)
        }
    }
}
