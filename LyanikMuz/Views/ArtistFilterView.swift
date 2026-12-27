import SwiftUI

struct ArtistFilterView: View {
    @EnvironmentObject var library: LibraryStore
    @Environment(\.dismiss) var dismiss
    @State private var artistName = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text("Какого исполнителя хотите послушать?")
                    .font(.headline)
                    .foregroundColor(.lmTextPrimary)

                TextField("Например, Хаски", text: $artistName)
                    .padding(12)
                    .background(Color.lmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .foregroundColor(.lmTextPrimary)
                    .autocorrectionDisabled()

                let results = library.tracks(byArtist: artistName)

                if !artistName.trimmingCharacters(in: .whitespaces).isEmpty {
                    if results.isEmpty {
                        Text("Среди ваших скачанных треков такого исполнителя нет.")
                            .foregroundColor(.lmTextSecondary)
                            .font(.subheadline)
                    } else {
                        ScrollView {
                            VStack(spacing: 10) {
                                ForEach(results) { track in
                                    TrackRow(track: track, queue: results)
                                }
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding(16)
            .background(Color.lmBackground.ignoresSafeArea())
            .navigationTitle("По исполнителю")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                        .foregroundColor(.lmLemon)
                }
            }
        }
    }
}
