import SwiftUI

struct SavedView: View {
    @Environment(\.repo) private var repo
    @State private var favorites: Set<String> = []
    @State private var properties: [Property] = []

    var body: some View {
        NavigationStack {
            Group {
                if properties.isEmpty {
                    ContentUnavailableView(
                        "No saved stays yet",
                        systemImage: "heart",
                        description: Text("Tap the heart on any property to save it here.")
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(properties) { prop in
                                NavigationLink(value: prop) {
                                    PropertyCard(
                                        property: prop, nights: 1,
                                        isFavorite: true,
                                        onFavorite: { toggle(prop.id) }
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(16)
                    }
                    .background(Theme.background)
                }
            }
            .navigationTitle("Saved")
            .navigationDestination(for: Property.self) { prop in
                PropertyDetailView(property: prop, criteria: SearchCriteria())
            }
            .task { await load() }
            .refreshable { await load() }
        }
    }

    private func load() async {
        favorites = await repo.favorites()
        properties = SampleData.properties.filter { favorites.contains($0.id) }
    }

    private func toggle(_ id: String) {
        Task {
            await repo.toggleFavorite(propertyId: id)
            await load()
        }
    }
}
