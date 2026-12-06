//
//  HarmonicaNotepadApp.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 11.07.2024.
//

import SwiftUI

@main
struct HarmonicaNotepadApp: App {
    @Bindable private var _appNavigation = AppNavigationModel()
    @State private var _layoutConfig = HarmonicaLayoutConfiguration()

    @UIApplicationDelegateAdaptor(AppDelegate.self)
    var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentTabsView(viewModel: ContentTabsViewModel())
                .environment(_appNavigation)
                .environment(_layoutConfig)
        }
    }
}
