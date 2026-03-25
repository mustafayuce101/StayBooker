import Foundation

enum BookingStatus: String, Codable {
    case pending, confirmed, completed, cancelled
}

struct GuestInfo: Codable, Equatable {
    var firstName: String = ""
    var lastName: String = ""
    var email: String = ""
    var phone: String = ""
    var specialRequests: String = ""

    var isValid: Bool {
        !firstName.isEmpty && !lastName.isEmpty && email.contains("@")
    }
}

struct Booking: Identifiable, Codable {
    let id: String
    let reference: String       // human-readable "SB-4X7K9M"
    let propertyId: String
    let propertyName: String
    let propertyImageURL: String?
    let city: String
    let roomTypeId: String
    let roomTypeName: String
    let checkIn: Date
    let checkOut: Date
    let adults: Int
    let children: Int
    let rooms: Int
    let guest: GuestInfo
    let nightlyRate: Decimal
    let taxesAndFees: Decimal
    var status: BookingStatus
    let createdAt: Date

    var nights: Int {
        max(1, Calendar.current.dateComponents([.day], from: checkIn, to: checkOut).day ?? 1)
    }
    var subtotal: Decimal { nightlyRate * Decimal(nights) * Decimal(rooms) }
    var total: Decimal { subtotal + taxesAndFees }

    /// Verified-stay gate: reviews only allowed once booking is completed.
    var canReview: Bool { status == .completed }
}

// MARK: - Reviews

struct Review: Identifiable, Codable {
    let id: String
    let propertyId: String
    let bookingId: String       // enforces verified-stay
    let authorName: String
    let authorCountry: String?
    let rating: Double          // 0–10
    let title: String
    let body: String
    let stayDate: Date
    let createdAt: Date
    let roomTypeName: String
    let nights: Int
    var hostReply: String?
}

// MARK: - Messaging

struct MessageThread: Identifiable, Codable {
    let id: String
    let propertyId: String
    let propertyName: String
    let propertyImageURL: String?
    let hostName: String
    var messages: [Message]
    var lastMessageAt: Date { messages.last?.sentAt ?? .distantPast }
    var unreadCount: Int { messages.filter { !$0.fromGuest && !$0.read }.count }
}

struct Message: Identifiable, Codable {
    let id: String
    let fromGuest: Bool
    let body: String
    let sentAt: Date
    var read: Bool
}

// MARK: - Profile

struct UserProfile: Codable {
    var displayName: String
    var email: String
    var phone: String
    var nationality: String
    var memberSince: Date
    var avatarURL: String?
}
