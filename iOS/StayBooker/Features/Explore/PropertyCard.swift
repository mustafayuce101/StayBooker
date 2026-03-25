import SwiftUI

struct PropertyCard: View {
    let property: Property
    let nights: Int
    let isFavorite: Bool
    let onFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image + overlays
            ZStack(alignment: .topTrailing) {
                RemoteImage(url: property.imageURLs.first)
                    .frame(height: 200)
                    .clipped()
                FavoriteButton(isFavorite: isFavorite, action: onFavorite)
                    .padding(12)
            }
            .overlay(alignment: .bottomLeading) {
                HStack(spacing: 6) {
                    Image(systemName: property.type.icon).font(.caption)
                    Text(property.type.label).font(.caption.weight(.semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.black.opacity(0.6), in: Capsule())
                .padding(12)
            }

            // Info
            VStack(alignment: .leading, spacing: 10) {
                // Title row with optional stars
                HStack(alignment: .top, spacing: 8) {
                    Text(property.name)
                        .font(.headline)
                        .lineLimit(2)
                    if let stars = property.starRating {
                        HStack(spacing: 1) {
                            ForEach(0..<stars, id: \.self) { _ in
                                Image(systemName: "star.fill").font(.system(size: 9))
                            }
                        }
                        .foregroundStyle(Theme.accent)
                    }
                    Spacer(minLength: 0)
                }

                // Location
                HStack(spacing: 4) {
                    Image(systemName: "mappin").font(.caption)
                    Text("\(property.neighborhood) · \(property.distanceFromCenterKm, specifier: "%.1f") km from centre")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)

                // Amenity chips (first 3)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(property.amenities.prefix(3)) { amenity in
                            AmenityChip(amenity: amenity)
                        }
                        if property.amenities.count > 3 {
                            Text("+\(property.amenities.count - 3)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 8)
                        }
                    }
                }

                Divider()

                // Rating + price
                HStack(alignment: .bottom) {
                    RatingBadge(rating: property.rating, label: property.ratingLabel, reviewCount: property.reviewCount)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("\(nights) night\(nights == 1 ? "" : "s")")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text((property.lowestNightlyRate * Decimal(nights)).currencyFormatted)
                            .font(.title3.bold())
                        Text("from \(property.lowestNightlyRate.currencyFormatted) / night")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(16)
        }
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
        .shadow(color: Theme.cardShadow, radius: 6, y: 3)
    }
}
