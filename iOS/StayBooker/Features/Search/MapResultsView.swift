import SwiftUI
import MapKit

struct MapResultsView: View {
    let properties: [Property]
    let nights: Int
    let favorites: Set<String>
    let onFavorite: (String) -> Void

    @State private var position: MapCameraPosition = .automatic
    @State private var selected: Property?

    var body: some View {
        ZStack(alignment: .bottom) {
            Map(position: $position, selection: Binding(
                get: { selected?.id },
                set: { id in selected = properties.first { $0.id == id } }
            )) {
                ForEach(properties) { prop in
                    Annotation(prop.name, coordinate: prop.coordinate) {
                        PricePin(
                            price: prop.lowestNightlyRate,
                            isSelected: selected?.id == prop.id
                        )
                        .onTapGesture { withAnimation { selected = prop } }
                    }
                    .tag(prop.id)
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .onAppear { fitToProperties() }
            .onChange(of: properties) { _, _ in fitToProperties() }

            if let selected {
                NavigationLink(value: selected) {
                    MapPropertyCard(
                        property: selected,
                        nights: nights,
                        isFavorite: favorites.contains(selected.id),
                        onFavorite: { onFavorite(selected.id) },
                        onClose: { withAnimation { self.selected = nil } }
                    )
                }
                .buttonStyle(.plain)
                .padding(12)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private func fitToProperties() {
        guard !properties.isEmpty else { return }
        let coords = properties.map(\.coordinate)
        let lats = coords.map(\.latitude)
        let lons = coords.map(\.longitude)
        let center = CLLocationCoordinate2D(
            latitude: (lats.min()! + lats.max()!) / 2,
            longitude: (lons.min()! + lons.max()!) / 2
        )
        let span = MKCoordinateSpan(
            latitudeDelta: max(0.05, (lats.max()! - lats.min()!) * 1.4),
            longitudeDelta: max(0.05, (lons.max()! - lons.min()!) * 1.4)
        )
        position = .region(MKCoordinateRegion(center: center, span: span))
    }
}

struct PricePin: View {
    let price: Decimal
    let isSelected: Bool

    var body: some View {
        Text(price.currencyFormatted)
            .font(.caption.bold())
            .foregroundStyle(isSelected ? .white : .primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? Theme.primary : .white)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(.black.opacity(0.1)))
            .shadow(color: .black.opacity(0.15), radius: 3, y: 2)
            .scaleEffect(isSelected ? 1.1 : 1)
    }
}

struct MapPropertyCard: View {
    let property: Property
    let nights: Int
    let isFavorite: Bool
    let onFavorite: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            RemoteImage(url: property.imageURLs.first)
                .frame(width: 110, height: 110)
                .clipped()
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top) {
                    Text(property.name).font(.subheadline.weight(.semibold)).lineLimit(2)
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                Text("\(property.neighborhood), \(property.city)").font(.caption).foregroundStyle(.secondary)
                Spacer(minLength: 0)
                HStack {
                    RatingBadge(rating: property.rating, label: property.ratingLabel, reviewCount: property.reviewCount, compact: true)
                    Spacer()
                    Text((property.lowestNightlyRate * Decimal(nights)).currencyFormatted)
                        .font(.subheadline.bold())
                }
            }
            .padding(12)
        }
        .frame(height: 110)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
    }
}
