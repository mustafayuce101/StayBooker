import Foundation
import CoreLocation

// MARK: - Core domain models
// Designed to map 1:1 with backend API contracts. Codable from day one.

enum PropertyType: String, Codable, CaseIterable, Identifiable {
    case hotel, apartment, hostel, villa, resort, guesthouse
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .hotel: "building.2"
        case .apartment: "building"
        case .hostel: "bed.double"
        case .villa: "house.lodge"
        case .resort: "beach.umbrella"
        case .guesthouse: "house"
        }
    }
}

enum Amenity: String, Codable, CaseIterable, Identifiable {
    case wifi, breakfast, parking, pool, airportShuttle, familyRooms,
         petFriendly, freeCancellation, airConditioning, spa, gym,
         kitchen, seaView, bar, roomService, nonSmoking
    var id: String { rawValue }
    var label: String {
        switch self {
        case .wifi: "Free WiFi"
        case .breakfast: "Breakfast included"
        case .parking: "Free parking"
        case .pool: "Swimming pool"
        case .airportShuttle: "Airport shuttle"
        case .familyRooms: "Family rooms"
        case .petFriendly: "Pet friendly"
        case .freeCancellation: "Free cancellation"
        case .airConditioning: "Air conditioning"
        case .spa: "Spa & wellness"
        case .gym: "Fitness centre"
        case .kitchen: "Kitchen"
        case .seaView: "Sea view"
        case .bar: "Bar"
        case .roomService: "Room service"
        case .nonSmoking: "Non-smoking rooms"
        }
    }
    var icon: String {
        switch self {
        case .wifi: "wifi"
        case .breakfast: "cup.and.saucer"
        case .parking: "car"
        case .pool: "figure.pool.swim"
        case .airportShuttle: "airplane.arrival"
        case .familyRooms: "figure.2.and.child.holdinghands"
        case .petFriendly: "pawprint"
        case .freeCancellation: "checkmark.shield"
        case .airConditioning: "snowflake"
        case .spa: "leaf"
        case .gym: "dumbbell"
        case .kitchen: "fork.knife"
        case .seaView: "water.waves"
        case .bar: "wineglass"
        case .roomService: "bell"
        case .nonSmoking: "nosign"
        }
    }
}

struct Property: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let type: PropertyType
    let city: String
    let neighborhood: String
    let address: String
    let latitude: Double
    let longitude: Double
    let description: String
    let imageURLs: [String]
    let amenities: [Amenity]
    let rating: Double          // 0–10 scale (Booking.com style)
    let reviewCount: Int
    let starRating: Int?        // official star rating for hotels
    let roomTypes: [RoomType]
    let hostName: String
    let checkInTime: String
    let checkOutTime: String
    let distanceFromCenterKm: Double

    var coordinate: CLLocationCoordinate2D {
        .init(latitude: latitude, longitude: longitude)
    }

    /// Lowest nightly rate across all room types.
    var lowestNightlyRate: Decimal {
        roomTypes.map(\.nightlyRate).min() ?? 0
    }

    var ratingLabel: String {
        switch rating {
        case 9.0...: "Exceptional"
        case 8.5...: "Fabulous"
        case 8.0...: "Very good"
        case 7.0...: "Good"
        case 6.0...: "Pleasant"
        default: "Review score"
        }
    }

    static func == (lhs: Property, rhs: Property) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct RoomType: Identifiable, Codable, Hashable {
    let id: String
    let name: String            // "Deluxe Double Room"
    let maxGuests: Int
    let bedConfiguration: String // "1 king bed" / "2 twin beds"
    let sizeSqm: Int?
    let nightlyRate: Decimal
    let freeCancellation: Bool
    let cancellationDeadlineDays: Int? // days before check-in
    let breakfastIncluded: Bool
    let roomAmenities: [Amenity]
    let photosURLs: [String]
    let availableCount: Int     // rooms left at this rate
}

// MARK: - Search

struct SearchCriteria: Equatable {
    var destination: String = ""
    var checkIn: Date = Calendar.current.date(byAdding: .day, value: 7, to: .now)!
    var checkOut: Date = Calendar.current.date(byAdding: .day, value: 10, to: .now)!
    var adults: Int = 2
    var children: Int = 0
    var rooms: Int = 1

    var nights: Int {
        max(1, Calendar.current.dateComponents([.day], from: checkIn, to: checkOut).day ?? 1)
    }
    var guestSummary: String {
        let guests = adults + children
        return "\(guests) guest\(guests == 1 ? "" : "s") · \(rooms) room\(rooms == 1 ? "" : "s")"
    }
    var dateSummary: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return "\(f.string(from: checkIn)) – \(f.string(from: checkOut))"
    }
}

enum SortOption: String, CaseIterable, Identifiable {
    case recommended, priceLowToHigh, priceHighToLow, ratingHighToLow, distanceFromCenter
    var id: String { rawValue }
    var label: String {
        switch self {
        case .recommended: "Our top picks"
        case .priceLowToHigh: "Price (lowest first)"
        case .priceHighToLow: "Price (highest first)"
        case .ratingHighToLow: "Top reviewed"
        case .distanceFromCenter: "Distance from centre"
        }
    }
}

struct SearchFilters: Equatable {
    var priceRange: ClosedRange<Double> = 0...1000
    var types: Set<PropertyType> = []
    var amenities: Set<Amenity> = []
    var minRating: Double = 0

    var activeCount: Int {
        var n = 0
        if priceRange != 0...1000 { n += 1 }
        if !types.isEmpty { n += 1 }
        if !amenities.isEmpty { n += 1 }
        if minRating > 0 { n += 1 }
        return n
    }
}
