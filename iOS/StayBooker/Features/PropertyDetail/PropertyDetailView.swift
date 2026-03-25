import SwiftUI
import MapKit

struct PropertyDetailView: View {
    let property: Property
    let criteria: SearchCriteria

    @Environment(\.repo) private var repo
    @Environment(\.dismiss) private var dismiss
    @State private var selectedRoom: RoomType?
    @State private var reviews: [Review] = []
    @State private var isFavorite = false
    @State private var showBooking = false
    @State private var showAllAmenities = false
    @State private var showReviews = false
    @State private var showMessaging = false

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    gallery
                    VStack(alignment: .leading, spacing: 24) {
                        header
                        Divider()
                        descriptionSection
                        Divider()
                        amenitiesSection
                        Divider()
                        locationSection
                        Divider()
                        roomsSection
                        Divider()
                        reviewsSection
                        Divider()
                        policiesSection
                        hostSection
                    }
                    .padding(20)
                    .padding(.bottom, 100) // space for sticky bar
                }
            }
            stickyPriceBar
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await repo.toggleFavorite(propertyId: property.id)
                        isFavorite.toggle()
                    }
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(isFavorite ? .red : .primary)
                }
            }
        }
        .sheet(item: $selectedRoom) { room in
            BookingFlowView(property: property, room: room, criteria: criteria)
        }
        .sheet(isPresented: $showAllAmenities) { allAmenitiesSheet }
        .sheet(isPresented: $showReviews) {
            ReviewsView(property: property, reviews: reviews)
        }
        .sheet(isPresented: $showMessaging) {
            MessagingView(property: property)
        }
        .task {
            isFavorite = await repo.favorites().contains(property.id)
            reviews = await repo.reviews(propertyId: property.id)
        }
    }

    // MARK: - Sections

    private var gallery: some View {
        TabView {
            ForEach(property.imageURLs, id: \.self) { url in
                RemoteImage(url: url)
            }
        }
        .tabViewStyle(.page)
        .frame(height: 320)
        .overlay(alignment: .bottomTrailing) {
            Text("\(property.imageURLs.count) photos")
                .font(.caption.weight(.medium))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.black.opacity(0.6), in: Capsule())
                .padding(16)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: property.type.icon).font(.caption)
                Text(property.type.label).font(.caption.weight(.semibold))
                if let stars = property.starRating {
                    HStack(spacing: 1) {
                        ForEach(0..<stars, id: \.self) { _ in
                            Image(systemName: "star.fill").font(.system(size: 9))
                        }
                    }.foregroundStyle(Theme.accent)
                }
            }
            .foregroundStyle(.secondary)

            Text(property.name).font(.title2.bold())

            HStack(spacing: 4) {
                Image(systemName: "mappin.circle.fill").foregroundStyle(Theme.primary)
                Text("\(property.neighborhood), \(property.city)").font(.subheadline)
            }

            RatingBadge(rating: property.rating, label: property.ratingLabel, reviewCount: property.reviewCount)
        }
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("About this property").font(.headline)
            Text(property.description).font(.subheadline).foregroundStyle(.secondary)
        }
    }

    private var amenitiesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Popular amenities").font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 14) {
                ForEach(property.amenities.prefix(6)) { amenity in
                    HStack(spacing: 10) {
                        Image(systemName: amenity.icon)
                            .font(.system(size: 16))
                            .foregroundStyle(Theme.primary)
                            .frame(width: 22)
                        Text(amenity.label).font(.subheadline)
                        Spacer(minLength: 0)
                    }
                }
            }
            if property.amenities.count > 6 {
                Button("Show all \(property.amenities.count) amenities") { showAllAmenities = true }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
    }

    private var allAmenitiesSheet: some View {
        NavigationStack {
            List(property.amenities) { a in
                Label(a.label, systemImage: a.icon)
            }
            .navigationTitle("Amenities")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Location").font(.headline)
            Map(initialPosition: .region(MKCoordinateRegion(
                center: property.coordinate,
                span: .init(latitudeDelta: 0.02, longitudeDelta: 0.02)
            ))) {
                Marker(property.name, coordinate: property.coordinate).tint(Theme.primary)
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .allowsHitTesting(false)
            Text(property.address).font(.caption).foregroundStyle(.secondary)
            Text("\(property.distanceFromCenterKm, specifier: "%.1f") km from city centre")
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    private var roomsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Select your room").font(.headline)
                Spacer()
                Text("\(criteria.nights) night\(criteria.nights == 1 ? "" : "s") · \(criteria.guestSummary)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            ForEach(property.roomTypes) { room in
                RoomTypeCard(room: room, nights: criteria.nights) {
                    selectedRoom = room
                }
            }
        }
    }

    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Guest reviews").font(.headline)
                Spacer()
                RatingBadge(rating: property.rating, label: property.ratingLabel, reviewCount: property.reviewCount, compact: true)
            }
            if reviews.isEmpty {
                Text("No reviews yet").font(.subheadline).foregroundStyle(.secondary)
            } else {
                ForEach(reviews.prefix(2)) { review in
                    ReviewRow(review: review)
                }
                Button("Read all \(property.reviewCount) reviews") { showReviews = true }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
    }

    private var policiesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Policies").font(.headline)
            policyRow(icon: "clock.arrow.circlepath", title: "Check-in", value: "From \(property.checkInTime)")
            policyRow(icon: "clock.arrow.circlepath", title: "Check-out", value: "Until \(property.checkOutTime)")
            if property.amenities.contains(.freeCancellation) {
                policyRow(icon: "checkmark.shield", title: "Cancellation", value: "Free cancellation available on selected rooms")
            }
            if property.amenities.contains(.petFriendly) {
                policyRow(icon: "pawprint", title: "Pets", value: "Pets allowed")
            }
        }
    }

    private func policyRow(icon: String, title: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundStyle(.secondary).frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.medium))
                Text(value).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var hostSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hosted by").font(.headline)
            HStack(spacing: 14) {
                Circle().fill(Theme.primary.gradient)
                    .frame(width: 48, height: 48)
                    .overlay(Text(String(property.hostName.prefix(1))).font(.headline).foregroundStyle(.white))
                VStack(alignment: .leading, spacing: 2) {
                    Text(property.hostName).font(.subheadline.weight(.semibold))
                    Text("Typically replies within an hour").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            Button {
                showMessaging = true
            } label: {
                Label("Message host", systemImage: "message")
            }
            .buttonStyle(SecondaryButtonStyle())
        }
    }

    private var stickyPriceBar: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 0) {
                Text("From").font(.caption).foregroundStyle(.secondary)
                Text(property.lowestNightlyRate.currencyFormatted).font(.title3.bold())
                Text("per night").font(.caption2).foregroundStyle(.secondary)
            }
            Button {
                selectedRoom = property.roomTypes.min { $0.nightlyRate < $1.nightlyRate }
            } label: {
                Text("Reserve")
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.regularMaterial)
        .overlay(Divider(), alignment: .top)
    }
}

// MARK: - Room card

struct RoomTypeCard: View {
    let room: RoomType
    let nights: Int
    let onReserve: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                RemoteImage(url: room.photosURLs.first)
                    .frame(width: 100, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 6) {
                    Text(room.name).font(.subheadline.weight(.semibold))
                    HStack(spacing: 4) {
                        Image(systemName: "bed.double").font(.caption)
                        Text(room.bedConfiguration).font(.caption)
                    }.foregroundStyle(.secondary)
                    if let size = room.sizeSqm {
                        HStack(spacing: 4) {
                            Image(systemName: "square.dashed").font(.caption)
                            Text("\(size) m²").font(.caption)
                        }.foregroundStyle(.secondary)
                    }
                    HStack(spacing: 4) {
                        Image(systemName: "person.2").font(.caption)
                        Text("Sleeps \(room.maxGuests)").font(.caption)
                    }.foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }

            // Policy badges
            HStack(spacing: 8) {
                if room.freeCancellation {
                    badge("Free cancellation", icon: "checkmark.circle.fill", color: .green)
                }
                if room.breakfastIncluded {
                    badge("Breakfast included", icon: "cup.and.saucer.fill", color: Theme.primary)
                }
            }

            if let deadline = room.cancellationDeadlineDays {
                Text("Cancel up to \(deadline) days before check-in")
                    .font(.caption).foregroundStyle(.green)
            } else if !room.freeCancellation {
                Text("Non-refundable").font(.caption).foregroundStyle(.orange)
            }

            Divider()

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 0) {
                    if room.availableCount <= 3 {
                        Text("Only \(room.availableCount) left").font(.caption.weight(.semibold)).foregroundStyle(.red)
                    }
                    Text((room.nightlyRate * Decimal(nights)).currencyFormatted).font(.title3.bold())
                    Text("\(room.nightlyRate.currencyFormatted) × \(nights) nights").font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Button("Reserve", action: onReserve)
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .padding(16)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.divider, lineWidth: 1))
    }

    private func badge(_ text: String, icon: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.caption2)
            Text(text).font(.caption2.weight(.medium))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
    }
}
