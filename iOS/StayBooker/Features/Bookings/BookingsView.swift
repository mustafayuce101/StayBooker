import SwiftUI

struct BookingsView: View {
    @Environment(\.repo) private var repo
    @State private var bookings: [Booking] = []

    private var upcoming: [Booking] {
        bookings.filter { $0.status == .confirmed && $0.checkIn >= .now }
            .sorted { $0.checkIn < $1.checkIn }
    }
    private var past: [Booking] {
        bookings.filter { $0.status == .completed || ($0.status == .confirmed && $0.checkIn < .now) }
            .sorted { $0.checkIn > $1.checkIn }
    }
    private var cancelled: [Booking] {
        bookings.filter { $0.status == .cancelled }
    }

    var body: some View {
        NavigationStack {
            Group {
                if bookings.isEmpty {
                    ContentUnavailableView("No bookings yet", systemImage: "suitcase",
                        description: Text("Your confirmed stays will appear here."))
                } else {
                    List {
                        if !upcoming.isEmpty {
                            Section("Upcoming") {
                                ForEach(upcoming) { BookingRow(booking: $0) }
                            }
                        }
                        if !past.isEmpty {
                            Section("Past") {
                                ForEach(past) { BookingRow(booking: $0) }
                            }
                        }
                        if !cancelled.isEmpty {
                            Section("Cancelled") {
                                ForEach(cancelled) { BookingRow(booking: $0) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("My Bookings")
            .navigationDestination(for: Booking.self) { booking in
                BookingDetailView(booking: booking)
            }
            .task { bookings = await repo.bookings() }
            .refreshable { bookings = await repo.bookings() }
        }
    }
}

struct BookingRow: View {
    let booking: Booking

    var body: some View {
        NavigationLink(value: booking) {
            HStack(spacing: 12) {
                RemoteImage(url: booking.propertyImageURL)
                    .frame(width: 70, height: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(booking.propertyName).font(.subheadline.weight(.semibold)).lineLimit(1)
                        if booking.status == .completed {
                            Image(systemName: "checkmark.circle.fill").font(.caption).foregroundStyle(.green)
                        }
                    }
                    Text(booking.city).font(.caption).foregroundStyle(.secondary)
                    Text("\(booking.checkIn.shortFormatted) → \(booking.checkOut.shortFormatted)")
                        .font(.caption).foregroundStyle(.secondary)
                    Text(booking.reference).font(.caption2.monospaced()).foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(booking.total.currencyFormatted).font(.subheadline.weight(.semibold))
                    statusBadge
                }
            }
            .padding(.vertical, 6)
        }
    }

    private var statusBadge: some View {
        Group {
            switch booking.status {
            case .confirmed:
                Text("Confirmed").font(.caption2.weight(.semibold)).foregroundStyle(.green)
            case .completed:
                Text("Completed").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
            case .cancelled:
                Text("Cancelled").font(.caption2.weight(.semibold)).foregroundStyle(.red)
            case .pending:
                Text("Pending").font(.caption2.weight(.semibold)).foregroundStyle(.orange)
            }
        }
    }
}

extension Booking: Hashable {
    static func == (lhs: Booking, rhs: Booking) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct BookingDetailView: View {
    let booking: Booking
    @Environment(\.repo) private var repo
    @State private var property: Property?
    @State private var showReviewSheet = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                RemoteImage(url: booking.propertyImageURL)
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(booking.reference).font(.title3.bold().monospaced())
                        Spacer()
                        statusChip
                    }
                    Divider()
                    infoRow("building.2", booking.propertyName, booking.city)
                    infoRow("bed.double", booking.roomTypeName, "\(booking.adults + booking.children) guests · \(booking.rooms) room\(booking.rooms == 1 ? "" : "s")")
                    infoRow("calendar", "\(booking.checkIn.shortFormatted) → \(booking.checkOut.shortFormatted)", "\(booking.nights) night\(booking.nights == 1 ? "" : "s")")
                    infoRow("person", "\(booking.guest.firstName) \(booking.guest.lastName)", booking.guest.email)
                    if !booking.guest.specialRequests.isEmpty {
                        infoRow("text.bubble", "Special requests", booking.guest.specialRequests)
                    }
                    Divider()
                    HStack {
                        Text("Total").font(.headline)
                        Spacer()
                        Text(booking.total.currencyFormatted).font(.headline)
                    }
                }
                .padding(16)
                .background(Theme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                if booking.canReview {
                    Button { showReviewSheet = true } label: {
                        Label("Leave a review", systemImage: "star.bubble")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
            }
            .padding(16)
        }
        .background(Theme.background)
        .navigationTitle("Booking details")
        .navigationBarTitleDisplayMode(.inline)
        .task { property = try? await repo.property(id: booking.propertyId) }
        .sheet(isPresented: $showReviewSheet) {
            if let property {
                WriteReviewView(booking: booking, property: property)
            }
        }
    }

    private var statusChip: some View {
        Text(booking.status.rawValue.capitalized)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(chipColor.opacity(0.15))
            .foregroundStyle(chipColor)
            .clipShape(Capsule())
    }
    private var chipColor: Color {
        switch booking.status {
        case .confirmed: .green
        case .completed: .blue
        case .cancelled: .red
        case .pending: .orange
        }
    }

    private func infoRow(_ icon: String, _ title: String, _ subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundStyle(Theme.primary).frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.medium))
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}
