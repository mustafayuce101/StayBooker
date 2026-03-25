import Foundation
import Observation

/// Single contract the UI depends on. Mock and HTTP implementations are interchangeable.
/// Backend wiring = implement HTTPStayRepository conforming to this, inject via @Environment.
protocol StayRepository {
    // Search
    func search(criteria: SearchCriteria, filters: SearchFilters, sort: SortOption) async throws -> [Property]
    func property(id: String) async throws -> Property?
    func suggestions(query: String) async -> [String]

    // Bookings
    func createBooking(property: Property, room: RoomType, criteria: SearchCriteria, guest: GuestInfo) async throws -> Booking
    func bookings() async -> [Booking]
    func cancelBooking(id: String) async throws

    // Favorites
    func favorites() async -> Set<String>
    func toggleFavorite(propertyId: String) async

    // Reviews
    func reviews(propertyId: String) async -> [Review]
    func submitReview(bookingId: String, propertyId: String, rating: Double, title: String, body: String) async throws -> Review

    // Messaging
    func threads() async -> [MessageThread]
    func thread(propertyId: String) async -> MessageThread?
    func sendMessage(propertyId: String, body: String) async throws -> Message

    // Profile
    func profile() async -> UserProfile
}

// MARK: - Mock implementation (observable so UI reacts to favorite/booking changes)

@Observable
final class MockStayRepository: StayRepository {

    private var _favorites: Set<String> = ["p4", "p9"]
    private var _bookings: [Booking] = []
    private var _reviews: [Review] = SampleData.reviews
    private var _threads: [String: MessageThread] = [:]

    init() {
        seedBookings()
        seedThreads()
    }

    // MARK: Search

    func search(criteria: SearchCriteria, filters: SearchFilters, sort: SortOption) async throws -> [Property] {
        try? await Task.sleep(for: .milliseconds(250)) // simulate network
        var results = SampleData.properties

        // destination
        if !criteria.destination.isEmpty {
            let q = criteria.destination.lowercased()
            results = results.filter {
                $0.city.lowercased().contains(q) || $0.neighborhood.lowercased().contains(q)
            }
        }
        // capacity
        let guests = criteria.adults + criteria.children
        results = results.filter { p in
            p.roomTypes.contains { $0.maxGuests * criteria.rooms >= guests }
        }
        // filters
        if !filters.types.isEmpty {
            results = results.filter { filters.types.contains($0.type) }
        }
        if !filters.amenities.isEmpty {
            results = results.filter { filters.amenities.isSubset(of: Set($0.amenities)) }
        }
        if filters.minRating > 0 {
            results = results.filter { $0.rating >= filters.minRating }
        }
        results = results.filter {
            let price = ($0.lowestNightlyRate as NSDecimalNumber).doubleValue
            return filters.priceRange.contains(price)
        }
        // sort
        switch sort {
        case .recommended:       results.sort { $0.rating * log(Double($0.reviewCount + 1)) > $1.rating * log(Double($1.reviewCount + 1)) }
        case .priceLowToHigh:    results.sort { $0.lowestNightlyRate < $1.lowestNightlyRate }
        case .priceHighToLow:    results.sort { $0.lowestNightlyRate > $1.lowestNightlyRate }
        case .ratingHighToLow:   results.sort { $0.rating > $1.rating }
        case .distanceFromCenter:results.sort { $0.distanceFromCenterKm < $1.distanceFromCenterKm }
        }
        return results
    }

    func property(id: String) async throws -> Property? {
        SampleData.properties.first { $0.id == id }
    }

    func suggestions(query: String) async -> [String] {
        guard !query.isEmpty else { return Array(SampleData.destinations.prefix(5)) }
        let q = query.lowercased()
        let cities = SampleData.destinations.filter { $0.lowercased().contains(q) }
        let hoods = Set(SampleData.properties.map(\.neighborhood)).filter { $0.lowercased().contains(q) }
        return Array((cities + hoods).prefix(8))
    }

    // MARK: Bookings

    func createBooking(property: Property, room: RoomType, criteria: SearchCriteria, guest: GuestInfo) async throws -> Booking {
        try? await Task.sleep(for: .milliseconds(600))
        let ref = "SB-" + String((0..<6).map { _ in "ABCDEFGHJKLMNPQRSTUVWXYZ23456789".randomElement()! })
        let subtotal = room.nightlyRate * Decimal(criteria.nights) * Decimal(criteria.rooms)
        let booking = Booking(
            id: UUID().uuidString, reference: ref,
            propertyId: property.id, propertyName: property.name,
            propertyImageURL: property.imageURLs.first, city: property.city,
            roomTypeId: room.id, roomTypeName: room.name,
            checkIn: criteria.checkIn, checkOut: criteria.checkOut,
            adults: criteria.adults, children: criteria.children, rooms: criteria.rooms,
            guest: guest, nightlyRate: room.nightlyRate,
            taxesAndFees: subtotal * Decimal(0.12),
            status: .confirmed, createdAt: .now
        )
        _bookings.insert(booking, at: 0)
        return booking
    }

    func bookings() async -> [Booking] { _bookings }

    func cancelBooking(id: String) async throws {
        if let idx = _bookings.firstIndex(where: { $0.id == id }) {
            _bookings[idx].status = .cancelled
        }
    }

    // MARK: Favorites

    func favorites() async -> Set<String> { _favorites }

    func toggleFavorite(propertyId: String) async {
        if _favorites.contains(propertyId) { _favorites.remove(propertyId) }
        else { _favorites.insert(propertyId) }
    }

    // MARK: Reviews (verified-stay enforced)

    func reviews(propertyId: String) async -> [Review] {
        _reviews.filter { $0.propertyId == propertyId }.sorted { $0.createdAt > $1.createdAt }
    }

    func submitReview(bookingId: String, propertyId: String, rating: Double, title: String, body: String) async throws -> Review {
        guard let booking = _bookings.first(where: { $0.id == bookingId }), booking.canReview else {
            throw RepoError.reviewNotAllowed
        }
        let review = Review(
            id: UUID().uuidString, propertyId: propertyId, bookingId: bookingId,
            authorName: SampleData.currentUser.displayName, authorCountry: SampleData.currentUser.nationality,
            rating: rating, title: title, body: body,
            stayDate: booking.checkIn, createdAt: .now,
            roomTypeName: booking.roomTypeName, nights: booking.nights, hostReply: nil
        )
        _reviews.insert(review, at: 0)
        return review
    }

    // MARK: Messaging

    func threads() async -> [MessageThread] {
        _threads.values.sorted { $0.lastMessageAt > $1.lastMessageAt }
    }

    func thread(propertyId: String) async -> MessageThread? { _threads[propertyId] }

    func sendMessage(propertyId: String, body: String) async throws -> Message {
        let msg = Message(id: UUID().uuidString, fromGuest: true, body: body, sentAt: .now, read: true)
        if _threads[propertyId] != nil {
            _threads[propertyId]!.messages.append(msg)
        } else if let prop = SampleData.properties.first(where: { $0.id == propertyId }) {
            _threads[propertyId] = MessageThread(
                id: UUID().uuidString, propertyId: propertyId, propertyName: prop.name,
                propertyImageURL: prop.imageURLs.first, hostName: prop.hostName, messages: [msg]
            )
        }
        // simulate host auto-reply
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2))
            let reply = Message(id: UUID().uuidString, fromGuest: false, body: "Thanks for your message! We'll get back to you shortly.", sentAt: .now, read: false)
            self?._threads[propertyId]?.messages.append(reply)
        }
        return msg
    }

    func profile() async -> UserProfile { SampleData.currentUser }

    // MARK: Seed

    private func seedBookings() {
        let p1 = SampleData.properties[0]
        let p11 = SampleData.properties.first { $0.id == "p11" }!
        // upcoming
        _bookings.append(Booking(
            id: "bk-upcoming", reference: "SB-K4M2X9",
            propertyId: p1.id, propertyName: p1.name, propertyImageURL: p1.imageURLs.first, city: p1.city,
            roomTypeId: p1.roomTypes[1].id, roomTypeName: p1.roomTypes[1].name,
            checkIn: .now.addingTimeInterval(14*86400), checkOut: .now.addingTimeInterval(17*86400),
            adults: 2, children: 0, rooms: 1,
            guest: GuestInfo(firstName: "Alex", lastName: "Morgan", email: "alex.morgan@example.com", phone: "+1 555 123 4567", specialRequests: "Late check-in around 10pm"),
            nightlyRate: p1.roomTypes[1].nightlyRate, taxesAndFees: 77.40,
            status: .confirmed, createdAt: .now.addingTimeInterval(-3*86400)
        ))
        // completed — eligible for review
        _bookings.append(Booking(
            id: "bk-completed", reference: "SB-R8N3P7",
            propertyId: p11.id, propertyName: p11.name, propertyImageURL: p11.imageURLs.first, city: p11.city,
            roomTypeId: p11.roomTypes[0].id, roomTypeName: p11.roomTypes[0].name,
            checkIn: .now.addingTimeInterval(-45*86400), checkOut: .now.addingTimeInterval(-41*86400),
            adults: 2, children: 0, rooms: 1,
            guest: GuestInfo(firstName: "Alex", lastName: "Morgan", email: "alex.morgan@example.com", phone: "+1 555 123 4567", specialRequests: ""),
            nightlyRate: p11.roomTypes[0].nightlyRate, taxesAndFees: 60.00,
            status: .completed, createdAt: .now.addingTimeInterval(-60*86400)
        ))
    }

    private func seedThreads() {
        let p1 = SampleData.properties[0]
        _threads[p1.id] = MessageThread(
            id: "th1", propertyId: p1.id, propertyName: p1.name,
            propertyImageURL: p1.imageURLs.first, hostName: p1.hostName,
            messages: [
                Message(id: "m1", fromGuest: true, body: "Hi! Is early check-in possible on the 14th?", sentAt: .now.addingTimeInterval(-2*86400), read: true),
                Message(id: "m2", fromGuest: false, body: "Hello Alex — we can offer check-in from 1pm if the room is ready. We'll confirm the day before.", sentAt: .now.addingTimeInterval(-2*86400 + 3600), read: true),
                Message(id: "m3", fromGuest: true, body: "Perfect, thank you!", sentAt: .now.addingTimeInterval(-2*86400 + 3700), read: true),
            ]
        )
    }
}

enum RepoError: LocalizedError {
    case reviewNotAllowed
    var errorDescription: String? {
        switch self {
        case .reviewNotAllowed: "You can only review properties after completing a stay."
        }
    }
}

// MARK: - Environment injection

import SwiftUI
private struct RepoKey: EnvironmentKey {
    static let defaultValue: MockStayRepository = MockStayRepository()
}
extension EnvironmentValues {
    var repo: MockStayRepository {
        get { self[RepoKey.self] }
        set { self[RepoKey.self] = newValue }
    }
}
