//
//  SongsListsServiceImpl.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData
import SwiftUI

final class SongsListsServiceImpl: SongsListsService {
    func isInList(songId: SongId, in context: ModelContext) -> Bool {
        let descriptor = FetchDescriptor<SongsList>(
            predicate: #Predicate { $0.songsData.contains(where: { $0.songId == songId }) }
        )
        let records = try? context.fetchCount(descriptor)
        return records ?? 0 > 0
    }

    func add(_ songId: SongId, to songsListId: SongsListId, in context: ModelContext) {
        let descriptor = FetchDescriptor<SongsList>(predicate: #Predicate { $0.id == songsListId })
        guard let songsList = try? context.fetch(descriptor).first else {
            assertionFailure("SongsList not found")
            return
        }

        let data = SongsListData(songsList: songsList, songId: songId)

        context.insert(data)

        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save SongsListData: \(error)")
        }
    }

    func add(_ songsList: SongsList, in context: ModelContext) {
        context.insert(songsList)
        try? context.save()
    }

    func saveChanges(in context: ModelContext) {
        try? context.save()
    }

    func resetOtherDefaults(except songsListId: SongsListId, in context: ModelContext) {
        let descriptor = FetchDescriptor<SongsList>(
            predicate: #Predicate { $0.id != songsListId && $0.isDefault }
        )
        if let others = try? context.fetch(descriptor) {
            for other in others {
                other.isDefault = false
            }
        }
    }

    func remove(by songId: SongId, in context: ModelContext) {
        if let data = _fetch(by: songId, in: context).first {
            context.delete(data)
            do {
                try context.save()
            } catch {
                assertionFailure("\(songId)")
            }
        }
    }

    func removeSong(_ songId: SongId, from songsList: SongsList, in context: ModelContext) {
        let songsListId = songsList.id
        let predicate = #Predicate<SongsListData> { data in
            data.songsList?.id == songsListId && data.songId == songId
        }

        let descriptor = FetchDescriptor<SongsListData>(predicate: predicate)

        do {
            if let join = try context.fetch(descriptor).first {
                context.delete(join)
                try context.save()
            }
        } catch {
            assertionFailure("Remove failed for \(songId) in list \(songsList.name): \(error)")
        }
    }

    func removeFromAllLists(_ songId: SongId, in context: ModelContext) {
        let predicate = #Predicate<SongsListData> { $0.songId == songId }

        let descriptor = FetchDescriptor<SongsListData>(predicate: predicate)

        do {
            let items = try context.fetch(descriptor)
            for item in items {
                context.delete(item)
            }
            try context.save()
        } catch {
            assertionFailure("Global remove failed for \(songId): \(error)")
        }
    }

    func deleteSong(_ song: HarmonicaSong, in context: ModelContext) {
        removeFromAllLists(
            song.id,
            in: context
        )
        context.delete(song)
        do {
            try context.save()
        } catch {
            assertionFailure("Delete failed for \(song.id): \(error)")
        }
    }

    // MARK: - Private
    private func _fetch(by songId: SongId, in context: ModelContext) -> [SongsListData] {
        let descriptor = FetchDescriptor<SongsListData>(predicate: #Predicate { $0.songId == songId })
        return (try? context.fetch(descriptor)) ?? []
    }
}
