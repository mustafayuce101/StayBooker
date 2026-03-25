import SwiftUI

/// Cached async image with consistent placeholder.
struct RemoteImage: View {
    let url: String?
    var contentMode: ContentMode = .fill

    var body: some View {
        AsyncImage(url: url.flatMap(URL.init)) { phase in
            switch phase {
            case .success(let img):
                img.resizable().aspectRatio(contentMode: contentMode)
            case .failure:
                placeholder.overlay(Image(systemName: "photo").foregroundStyle(.secondary))
            case .empty:
                placeholder.overlay(ProgressView())
            @unknown default:
                placeholder
            }
        }
    }

    private var placeholder: some View {
        LinearGradient(colors: [Color.gray.opacity(0.2), Color.gray.opacity(0.1)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Rating score pill — green box with score + label.
struct RatingBadge: View {
    let rating: Double
    let label: String
    let reviewCount: Int
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 8) {
            Text(String(format: "%.1f", rating))
                .font(compact ? .caption.bold() : .subheadline.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, compact ? 6 : 8)
                .padding(.vertical, compact ? 3 : 5)
                .background(Theme.ratingGreen)
                .clipShape(RoundedRectangle(cornerRadius: 6))
            if !compact {
                VStack(alignment: .leading, spacing: 0) {
                    Text(label).font(.caption.weight(.semibold))
                    Text("\(reviewCount) reviews").font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }
}

/// Heart toggle.
struct FavoriteButton: View {
    let isFavorite: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(isFavorite ? .red : .white)
                .padding(10)
                .background(.black.opacity(0.35), in: Circle())
        }
        .buttonStyle(.plain)
    }
}

/// Amenity pill.
struct AmenityChip: View {
    let amenity: Amenity
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: amenity.icon).font(.caption)
            Text(amenity.label).font(.caption)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Theme.surface)
        .clipShape(Capsule())
    }
}
