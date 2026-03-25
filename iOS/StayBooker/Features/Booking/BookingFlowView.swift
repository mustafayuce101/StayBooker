import SwiftUI

struct BookingFlowView: View {
    let property: Property
    let room: RoomType
    let criteria: SearchCriteria

    @Environment(\.repo) private var repo
    @Environment(\.dismiss) private var dismiss
    @State private var step: Step = .guestInfo
    @State private var guest = GuestInfo()
    @State private var isSubmitting = false
    @State private var confirmed: Booking?
    @State private var error: String?

    enum Step { case guestInfo, payment, confirmation }

    var body: some View {
        NavigationStack {
            Group {
                switch step {
                case .guestInfo: guestInfoStep
                case .payment:   paymentStep
                case .confirmation:
                    if let confirmed { ConfirmationView(booking: confirmed, property: property) }
                }
            }
            .navigationTitle(step == .confirmation ? "Booking confirmed" : "Complete booking")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if step != .confirmation {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
                if step == .confirmation {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
            }
            .interactiveDismissDisabled(step == .confirmation || isSubmitting)
        }
    }

    // MARK: - Step 1: Guest info

    private var guestInfoStep: some View {
        Form {
            Section {
                bookingSummaryCard
            }
            Section("Guest details") {
                TextField("First name", text: $guest.firstName).textContentType(.givenName)
                TextField("Last name", text: $guest.lastName).textContentType(.familyName)
                TextField("Email", text: $guest.email)
                    .textContentType(.emailAddress).keyboardType(.emailAddress)
                    .autocapitalization(.none)
                TextField("Phone", text: $guest.phone)
                    .textContentType(.telephoneNumber).keyboardType(.phonePad)
            }
            Section("Special requests") {
                TextField("e.g. late check-in, quiet room…", text: $guest.specialRequests, axis: .vertical)
                    .lineLimit(3...6)
                Text("Requests are not guaranteed but the property will do its best.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section {
                Button("Continue to payment") { withAnimation { step = .payment } }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!guest.isValid)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
        }
    }

    // MARK: - Step 2: Payment summary

    private var paymentStep: some View {
        Form {
            Section { bookingSummaryCard }
            Section("Price breakdown") {
                priceRow("\(room.nightlyRate.currencyFormatted) × \(criteria.nights) nights × \(criteria.rooms) room\(criteria.rooms == 1 ? "" : "s")",
                         value: subtotal)
                priceRow("Taxes & fees (12%)", value: taxes)
                Divider()
                HStack {
                    Text("Total").font(.headline)
                    Spacer()
                    Text(total.currencyFormatted).font(.headline)
                }
            }
            Section("Cancellation policy") {
                if room.freeCancellation, let days = room.cancellationDeadlineDays {
                    Label("Free cancellation until \(days) days before check-in", systemImage: "checkmark.shield")
                        .foregroundStyle(.green)
                        .font(.subheadline)
                } else {
                    Label("Non-refundable — you'll be charged the full amount", systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                        .font(.subheadline)
                }
            }
            Section("Payment method") {
                HStack {
                    Image(systemName: "creditcard.fill").foregroundStyle(Theme.primary)
                    Text("Visa •••• 4242")
                    Spacer()
                    Text("Change").font(.caption).foregroundStyle(Theme.primary)
                }
                Text("You won't be charged until check-in.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section {
                Button(action: submit) {
                    if isSubmitting {
                        HStack { ProgressView().tint(.white); Text("Processing…") }
                    } else {
                        Text("Confirm booking · \(total.currencyFormatted)")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isSubmitting)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                if let error {
                    Text(error).font(.caption).foregroundStyle(.red)
                }
                Button("Back") { withAnimation { step = .guestInfo } }
                    .frame(maxWidth: .infinity)
                    .font(.subheadline)
            }
        }
    }

    private var bookingSummaryCard: some View {
        HStack(spacing: 12) {
            RemoteImage(url: property.imageURLs.first)
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 4) {
                Text(property.name).font(.subheadline.weight(.semibold)).lineLimit(1)
                Text(room.name).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                Text("\(criteria.checkIn.shortFormatted) → \(criteria.checkOut.shortFormatted)")
                    .font(.caption).foregroundStyle(.secondary)
                Text(criteria.guestSummary).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }

    private func priceRow(_ label: String, value: Decimal) -> some View {
        HStack {
            Text(label).font(.subheadline)
            Spacer()
            Text(value.currencyFormatted).font(.subheadline)
        }
    }

    private var subtotal: Decimal { room.nightlyRate * Decimal(criteria.nights) * Decimal(criteria.rooms) }
    private var taxes: Decimal { subtotal * Decimal(0.12) }
    private var total: Decimal { subtotal + taxes }

    private func submit() {
        isSubmitting = true
        error = nil
        Task {
            do {
                let booking = try await repo.createBooking(property: property, room: room, criteria: criteria, guest: guest)
                await MainActor.run {
                    confirmed = booking
                    isSubmitting = false
                    withAnimation { step = .confirmation }
                }
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                    isSubmitting = false
                }
            }
        }
    }
}

// MARK: - Confirmation

struct ConfirmationView: View {
    let booking: Booking
    let property: Property

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.green)
                    .padding(.top, 32)

                VStack(spacing: 8) {
                    Text("You're going to \(property.city)!").font(.title2.bold())
                    Text("Confirmation sent to \(booking.guest.email)")
                        .font(.subheadline).foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 16) {
                    referenceRow
                    Divider()
                    detailRow(icon: "building.2", title: property.name, subtitle: property.address)
                    detailRow(icon: "bed.double", title: booking.roomTypeName, subtitle: "\(booking.adults + booking.children) guests · \(booking.rooms) room\(booking.rooms == 1 ? "" : "s")")
                    detailRow(icon: "calendar", title: "\(booking.checkIn.shortFormatted) → \(booking.checkOut.shortFormatted)", subtitle: "\(booking.nights) night\(booking.nights == 1 ? "" : "s")")
                    detailRow(icon: "clock", title: "Check-in from \(property.checkInTime)", subtitle: "Check-out by \(property.checkOutTime)")
                    Divider()
                    HStack {
                        Text("Total paid").font(.subheadline)
                        Spacer()
                        Text(booking.total.currencyFormatted).font(.headline)
                    }
                }
                .padding(20)
                .background(Theme.surface)
                .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
                .padding(.horizontal)
            }
            .padding(.bottom, 32)
        }
    }

    private var referenceRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Booking reference").font(.caption).foregroundStyle(.secondary)
                Text(booking.reference).font(.title3.bold().monospaced())
            }
            Spacer()
            Image(systemName: "qrcode").font(.system(size: 44)).foregroundStyle(.secondary)
        }
    }

    private func detailRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon).foregroundStyle(Theme.primary).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.medium))
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
    }
}
