import Testing
@testable import HarmonicaNotepad

@Suite("Song extra data")
struct SongExtraDataTests {
    @Test("a new song is not a favorite")
    func favoriteDefaultsToFalse() {
        let song = HarmonicaSong.new()

        #expect(song.isFavorite == false)
    }

    @Test("the favorite flag is kept in the encoded extra data")
    func favoritePersistsInExtra() {
        let song = HarmonicaSong.new()

        song.isFavorite = true

        let stored: Bool? = song.extra.get(for: .isFavorite)
        #expect(stored == true)
        #expect(song.isFavorite)

        song.isFavorite = false

        #expect(song.isFavorite == false)
    }

    @Test("a new song has an empty title and an empty melody")
    func newSongIsEmpty() {
        let song = HarmonicaSong.new()

        #expect(song.title.isEmpty)
        #expect(song.melody.notes.isEmpty)
    }
}
