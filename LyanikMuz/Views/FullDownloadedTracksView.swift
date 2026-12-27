import SwiftUI

struct FullDownloadedTracksView: View {
    @EnvironmentObject var library: LibraryStore

    var body: some View {
        let sortedTracks = library.tracks.sorted(by: { $0.dateAdded > $1.dateAdded })
        
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(sortedTracks) { track in
                    TrackRow(track: track, queue: sortedTracks)
                }
            }
            .padding(16)
            .padding(.bottom, 100)
        }
        .background(Color.lmBackground.ignoresSafeArea())
        .navigationTitle("Скачанные треки")
        .navigationBarTitleDisplayMode(.inline)
    }
}
