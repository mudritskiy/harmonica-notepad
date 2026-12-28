import SwiftUI

struct SettingsView: View {
    var body: some View {
        List {
            NavigationLink("Backup & Restore", value: SongListRoute.backupRestore)
        }
        .scrollContentBackground(.hidden)
        .readableWidth()
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Settings")
    }
}
