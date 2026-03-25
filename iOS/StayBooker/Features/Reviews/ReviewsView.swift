import SwiftUI

struct ReviewsView: View {
    let property: Property
    let reviews: [Review]

    @Environment(\.repo) private var repo
    @Environment(\.dismiss) private var dismiss
    @State private var eligibleBooking: Booking?
    @State private var showWriteReview = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    summaryHeader
                    if let eligibleBooking {
                        writeReviewPrompt(booking: eligibleBooking)
                    }
                    ForEach(reviews) { ReviewRow(review: $0) }
                }
                .padding(20)
            }
            .navigationTitle("Reviews")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .sheet(isPresented: $showWriteReview) {
                if let eligibleBooking {
                    WriteReviewView(booking: eligibleBooking, property: property)
                }
            }
            .task {
                // Verified-stay gate: find a completed booking for this property
                let bookings = await repo.bookings()
                eligibleBooking = bookings.first {
                    $0.propertyId == property.id && $0.canReview
                }
            }
        }
    }

    private var summaryHeader: some View {
        HStack(spacing: 16) {
            VStack(spacing: 4) {
                Text(String(format: "%.1f", property.rating))
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.white)
                Text(property.ratingLabel).font(.caption.weight(.semibold)).foregroundStyle(.white)
            }
            .frame(width: 100, height: 100)
            .background(Theme.ratingGreen)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 6) {
                Text("\(property.reviewCount) verified reviews")
                    .font(.headline)
                Text("All reviews are from guests who completed a stay at this property.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func writeReviewPrompt(booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
                Text("You stayed here in \(booking.checkIn.formatted(.dateTime.month(.wide)))").font(.subheadline.weight(.semibold))
            }
            Button("Write your review") { showWriteReview = true }
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(16)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.green, lineWidth: 1))
    }
}

struct ReviewRow: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Circle().fill(Theme.primary.gradient)
                    .frame(width: 40, height: 40)
                    .overlay(Text(String(review.authorName.prefix(1))).font(.subheadline.bold()).foregroundStyle(.white))
                VStack(alignment: .leading, spacing: 2) {
                    Text(review.authorName).font(.subheadline.weight(.semibold))
                    if let country = review.authorCountry {
                        Text(country).font(.caption).foregroundStyle(.secondary)
                    }
                    Text("\(review.roomTypeName) · \(review.nights) night\(review.nights == 1 ? "" : "s") · \(review.stayDate.formatted(.dateTime.month().year()))")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Text(String(format: "%.1f", review.rating))
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Theme.ratingGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            Text(review.title).font(.subheadline.weight(.semibold))
            Text(review.body).font(.subheadline).foregroundStyle(.secondary)
            if let reply = review.hostReply {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Host reply").font(.caption.weight(.semibold))
                    Text(reply).font(.caption).foregroundStyle(.secondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.background)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(16)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct WriteReviewView: View {
    let booking: Booking
    let property: Property

    @Environment(\.repo) private var repo
    @Environment(\.dismiss) private var dismiss
    @State private var rating: Double = 8
    @State private var title = ""
    @State private var body_ = ""
    @State private var submitting = false
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Your stay") {
                    HStack(spacing: 12) {
                        RemoteImage(url: booking.propertyImageURL).frame(width: 60, height: 60).clipShape(RoundedRectangle(cornerRadius: 8))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(property.name).font(.subheadline.weight(.semibold))
                            Text("\(booking.roomTypeName) · \(booking.nights) nights").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    HStack {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
                        Text("Verified stay").font(.caption.weight(.semibold)).foregroundStyle(.green)
                    }
                }
                Section("Rating") {
                    VStack(spacing: 8) {
                        Text(String(format: "%.1f", rating)).font(.largeTitle.bold())
                        Slider(value: $rating, in: 1...10, step: 0.5)
                    }
                    .padding(.vertical, 8)
                }
                Section("Review") {
                    TextField("Give your review a title", text: $title)
                    TextField("Tell future guests what you loved and any tips…", text: $body_, axis: .vertical)
                        .lineLimit(5...10)
                }
                Section {
                    Button(action: submit) {
                        if submitting { ProgressView() } else { Text("Submit review") }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(title.isEmpty || body_.isEmpty || submitting)
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                    if let error { Text(error).font(.caption).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Write a review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
    }

    private func submit() {
        submitting = true
        Task {
            do {
                _ = try await repo.submitReview(bookingId: booking.id, propertyId: property.id, rating: rating, title: title, body: body_)
                await MainActor.run { dismiss() }
            } catch {
                await MainActor.run { self.error = error.localizedDescription; submitting = false }
            }
        }
    }
}
