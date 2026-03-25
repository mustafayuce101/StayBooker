import Foundation

/// Realistic seed data. Uses picsum.photos with stable seeds so images are consistent across runs.
enum SampleData {

    static func img(_ seed: String, _ w: Int = 800, _ h: Int = 600) -> String {
        "https://picsum.photos/seed/\(seed)/\(w)/\(h)"
    }

    static let destinations = [
        "Lisbon", "Barcelona", "Amsterdam", "Rome", "Istanbul",
        "Tokyo", "Bangkok", "New York", "Paris", "Dubai"
    ]

    static let properties: [Property] = [
        // ───────── LISBON ─────────
        Property(
            id: "p1", name: "Alfama Heritage Hotel", type: .hotel,
            city: "Lisbon", neighborhood: "Alfama",
            address: "Rua de São João da Praça 12, 1100-519 Lisbon",
            latitude: 38.7108, longitude: -9.1299,
            description: "Boutique hotel in Lisbon's oldest district with rooftop terrace overlooking the Tagus River. Restored 18th-century building with original azulejo tiles throughout.",
            imageURLs: [img("alfama1"), img("alfama2"), img("alfama3"), img("alfama4"), img("alfama5")],
            amenities: [.wifi, .breakfast, .airConditioning, .bar, .roomService, .nonSmoking, .freeCancellation],
            rating: 9.2, reviewCount: 1847, starRating: 4,
            roomTypes: [
                RoomType(id: "p1r1", name: "Classic Double Room", maxGuests: 2, bedConfiguration: "1 queen bed", sizeSqm: 22, nightlyRate: 148, freeCancellation: true, cancellationDeadlineDays: 3, breakfastIncluded: false, roomAmenities: [.wifi, .airConditioning], photosURLs: [img("alfama-r1")], availableCount: 3),
                RoomType(id: "p1r2", name: "Superior Room with River View", maxGuests: 2, bedConfiguration: "1 king bed", sizeSqm: 28, nightlyRate: 215, freeCancellation: true, cancellationDeadlineDays: 3, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning, .seaView], photosURLs: [img("alfama-r2")], availableCount: 2),
                RoomType(id: "p1r3", name: "Junior Suite", maxGuests: 3, bedConfiguration: "1 king bed + sofa bed", sizeSqm: 42, nightlyRate: 298, freeCancellation: false, cancellationDeadlineDays: nil, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning, .seaView, .roomService], photosURLs: [img("alfama-r3")], availableCount: 1),
            ],
            hostName: "Heritage Hotels Group", checkInTime: "15:00", checkOutTime: "11:00",
            distanceFromCenterKm: 0.8
        ),
        Property(
            id: "p2", name: "Bairro Alto Loft Apartments", type: .apartment,
            city: "Lisbon", neighborhood: "Bairro Alto",
            address: "Travessa da Queimada 37, 1200-365 Lisbon",
            latitude: 38.7118, longitude: -9.1445,
            description: "Self-catering loft apartments in the heart of Lisbon nightlife. Full kitchen, washer, and a quiet inner courtyard. Perfect for longer stays.",
            imageURLs: [img("bairro1"), img("bairro2"), img("bairro3"), img("bairro4")],
            amenities: [.wifi, .kitchen, .airConditioning, .familyRooms, .nonSmoking],
            rating: 8.7, reviewCount: 623, starRating: nil,
            roomTypes: [
                RoomType(id: "p2r1", name: "Studio Loft", maxGuests: 2, bedConfiguration: "1 double bed", sizeSqm: 35, nightlyRate: 89, freeCancellation: true, cancellationDeadlineDays: 5, breakfastIncluded: false, roomAmenities: [.wifi, .kitchen, .airConditioning], photosURLs: [img("bairro-r1")], availableCount: 4),
                RoomType(id: "p2r2", name: "Two-Bedroom Apartment", maxGuests: 5, bedConfiguration: "2 double beds + sofa bed", sizeSqm: 68, nightlyRate: 165, freeCancellation: true, cancellationDeadlineDays: 5, breakfastIncluded: false, roomAmenities: [.wifi, .kitchen, .airConditioning, .familyRooms], photosURLs: [img("bairro-r2")], availableCount: 2),
            ],
            hostName: "Maria Fernandes", checkInTime: "16:00", checkOutTime: "10:00",
            distanceFromCenterKm: 0.4
        ),
        Property(
            id: "p3", name: "Lisbon Nomad Hostel", type: .hostel,
            city: "Lisbon", neighborhood: "Baixa",
            address: "Rua dos Fanqueiros 280, 1100-232 Lisbon",
            latitude: 38.7123, longitude: -9.1366,
            description: "Award-winning social hostel with coworking space, daily events, and free walking tours. Mix of dorms and private rooms.",
            imageURLs: [img("nomad1"), img("nomad2"), img("nomad3")],
            amenities: [.wifi, .breakfast, .bar, .nonSmoking, .airConditioning],
            rating: 9.0, reviewCount: 3421, starRating: nil,
            roomTypes: [
                RoomType(id: "p3r1", name: "Bed in 6-Bed Mixed Dorm", maxGuests: 1, bedConfiguration: "1 bunk bed", sizeSqm: nil, nightlyRate: 28, freeCancellation: true, cancellationDeadlineDays: 1, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning], photosURLs: [img("nomad-r1")], availableCount: 8),
                RoomType(id: "p3r2", name: "Private Double Room, Shared Bath", maxGuests: 2, bedConfiguration: "1 double bed", sizeSqm: 14, nightlyRate: 72, freeCancellation: true, cancellationDeadlineDays: 1, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning], photosURLs: [img("nomad-r2")], availableCount: 3),
            ],
            hostName: "Nomad Hostels", checkInTime: "14:00", checkOutTime: "11:00",
            distanceFromCenterKm: 0.2
        ),
        Property(
            id: "p4", name: "Cascais Beachfront Villa", type: .villa,
            city: "Lisbon", neighborhood: "Cascais",
            address: "Av. Rei Humberto II de Itália, 2750-800 Cascais",
            latitude: 38.6979, longitude: -9.4215,
            description: "Private villa with infinity pool 50m from the beach. Four bedrooms, garden, outdoor dining, and daily housekeeping available.",
            imageURLs: [img("cascais1"), img("cascais2"), img("cascais3"), img("cascais4"), img("cascais5"), img("cascais6")],
            amenities: [.wifi, .pool, .parking, .kitchen, .seaView, .petFriendly, .familyRooms, .airConditioning],
            rating: 9.6, reviewCount: 188, starRating: nil,
            roomTypes: [
                RoomType(id: "p4r1", name: "Entire Villa · 4 Bedrooms", maxGuests: 8, bedConfiguration: "3 king beds + 2 singles", sizeSqm: 280, nightlyRate: 720, freeCancellation: true, cancellationDeadlineDays: 14, breakfastIncluded: false, roomAmenities: [.wifi, .pool, .kitchen, .seaView, .parking], photosURLs: [img("cascais-r1")], availableCount: 1),
            ],
            hostName: "Coastal Villas Portugal", checkInTime: "16:00", checkOutTime: "10:00",
            distanceFromCenterKm: 28.5
        ),
        Property(
            id: "p5", name: "Tivoli Palace Resort & Spa", type: .resort,
            city: "Lisbon", neighborhood: "Sintra",
            address: "Estrada da Lagoa Azul, 2710-405 Sintra",
            latitude: 38.7812, longitude: -9.4156,
            description: "Five-star resort set in a 19th-century palace amid the Sintra hills. Michelin-starred restaurant, full spa, and indoor/outdoor pools.",
            imageURLs: [img("tivoli1"), img("tivoli2"), img("tivoli3"), img("tivoli4"), img("tivoli5")],
            amenities: [.wifi, .pool, .spa, .gym, .breakfast, .parking, .bar, .roomService, .airConditioning, .airportShuttle, .freeCancellation],
            rating: 9.4, reviewCount: 2156, starRating: 5,
            roomTypes: [
                RoomType(id: "p5r1", name: "Deluxe Garden Room", maxGuests: 2, bedConfiguration: "1 king bed", sizeSqm: 38, nightlyRate: 345, freeCancellation: true, cancellationDeadlineDays: 7, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning, .roomService], photosURLs: [img("tivoli-r1")], availableCount: 5),
                RoomType(id: "p5r2", name: "Palace Suite", maxGuests: 4, bedConfiguration: "1 king + 1 sofa bed", sizeSqm: 85, nightlyRate: 890, freeCancellation: true, cancellationDeadlineDays: 7, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning, .roomService, .spa], photosURLs: [img("tivoli-r2")], availableCount: 1),
            ],
            hostName: "Tivoli Hotels & Resorts", checkInTime: "15:00", checkOutTime: "12:00",
            distanceFromCenterKm: 24.0
        ),

        // ───────── BARCELONA ─────────
        Property(
            id: "p6", name: "Casa Eixample Boutique", type: .hotel,
            city: "Barcelona", neighborhood: "Eixample",
            address: "Carrer de Mallorca 255, 08008 Barcelona",
            latitude: 41.3949, longitude: 2.1619,
            description: "Modernist townhouse hotel on a quiet Eixample block. Rooftop plunge pool, honesty bar, and curated art in every room.",
            imageURLs: [img("eixample1"), img("eixample2"), img("eixample3"), img("eixample4")],
            amenities: [.wifi, .pool, .bar, .airConditioning, .nonSmoking, .breakfast, .freeCancellation],
            rating: 9.1, reviewCount: 942, starRating: 4,
            roomTypes: [
                RoomType(id: "p6r1", name: "Interior Double", maxGuests: 2, bedConfiguration: "1 queen bed", sizeSqm: 20, nightlyRate: 168, freeCancellation: true, cancellationDeadlineDays: 2, breakfastIncluded: false, roomAmenities: [.wifi, .airConditioning], photosURLs: [img("eixample-r1")], availableCount: 4),
                RoomType(id: "p6r2", name: "Balcony Room", maxGuests: 2, bedConfiguration: "1 king bed", sizeSqm: 26, nightlyRate: 235, freeCancellation: true, cancellationDeadlineDays: 2, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning], photosURLs: [img("eixample-r2")], availableCount: 2),
            ],
            hostName: "Casa Hotels", checkInTime: "15:00", checkOutTime: "11:00",
            distanceFromCenterKm: 1.5
        ),
        Property(
            id: "p7", name: "Gòtic Quarter Guesthouse", type: .guesthouse,
            city: "Barcelona", neighborhood: "Barri Gòtic",
            address: "Carrer dels Banys Nous 14, 08002 Barcelona",
            latitude: 41.3825, longitude: 2.1759,
            description: "Family-run guesthouse in a medieval building steps from the cathedral. Simple, spotless rooms with exposed stone walls.",
            imageURLs: [img("gotic1"), img("gotic2"), img("gotic3")],
            amenities: [.wifi, .airConditioning, .nonSmoking],
            rating: 8.3, reviewCount: 1289, starRating: nil,
            roomTypes: [
                RoomType(id: "p7r1", name: "Standard Double", maxGuests: 2, bedConfiguration: "1 double bed", sizeSqm: 16, nightlyRate: 78, freeCancellation: false, cancellationDeadlineDays: nil, breakfastIncluded: false, roomAmenities: [.wifi, .airConditioning], photosURLs: [img("gotic-r1")], availableCount: 6),
                RoomType(id: "p7r2", name: "Triple Room", maxGuests: 3, bedConfiguration: "1 double + 1 single", sizeSqm: 22, nightlyRate: 112, freeCancellation: true, cancellationDeadlineDays: 3, breakfastIncluded: false, roomAmenities: [.wifi, .airConditioning, .familyRooms], photosURLs: [img("gotic-r2")], availableCount: 2),
            ],
            hostName: "Família Puig", checkInTime: "14:00", checkOutTime: "11:00",
            distanceFromCenterKm: 0.3
        ),
        Property(
            id: "p8", name: "W Barcelona Beachside", type: .hotel,
            city: "Barcelona", neighborhood: "Barceloneta",
            address: "Plaça Rosa dels Vents 1, 08039 Barcelona",
            latitude: 41.3685, longitude: 2.1902,
            description: "Iconic sail-shaped hotel on Barceloneta beach. Floor-to-ceiling windows, rooftop bar with 360° views, and direct beach access.",
            imageURLs: [img("wbar1"), img("wbar2"), img("wbar3"), img("wbar4"), img("wbar5")],
            amenities: [.wifi, .pool, .spa, .gym, .seaView, .bar, .roomService, .airConditioning, .parking, .petFriendly],
            rating: 8.8, reviewCount: 4372, starRating: 5,
            roomTypes: [
                RoomType(id: "p8r1", name: "Wonderful Room", maxGuests: 2, bedConfiguration: "1 king bed", sizeSqm: 40, nightlyRate: 310, freeCancellation: true, cancellationDeadlineDays: 3, breakfastIncluded: false, roomAmenities: [.wifi, .airConditioning, .seaView], photosURLs: [img("wbar-r1")], availableCount: 8),
                RoomType(id: "p8r2", name: "Fabulous Sea View Suite", maxGuests: 3, bedConfiguration: "1 king + sofa bed", sizeSqm: 65, nightlyRate: 620, freeCancellation: false, cancellationDeadlineDays: nil, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning, .seaView, .roomService], photosURLs: [img("wbar-r2")], availableCount: 2),
            ],
            hostName: "W Hotels", checkInTime: "15:00", checkOutTime: "12:00",
            distanceFromCenterKm: 2.8
        ),

        // ───────── AMSTERDAM ─────────
        Property(
            id: "p9", name: "Canal House Jordaan", type: .apartment,
            city: "Amsterdam", neighborhood: "Jordaan",
            address: "Egelantiersgracht 72, 1015 RL Amsterdam",
            latitude: 52.3760, longitude: 4.8830,
            description: "17th-century canal house split into serviced apartments. Original beams, canal views, bikes included.",
            imageURLs: [img("jordaan1"), img("jordaan2"), img("jordaan3"), img("jordaan4")],
            amenities: [.wifi, .kitchen, .nonSmoking, .familyRooms],
            rating: 9.3, reviewCount: 456, starRating: nil,
            roomTypes: [
                RoomType(id: "p9r1", name: "Canal-Side Apartment", maxGuests: 4, bedConfiguration: "1 king + 1 sofa bed", sizeSqm: 55, nightlyRate: 245, freeCancellation: true, cancellationDeadlineDays: 7, breakfastIncluded: false, roomAmenities: [.wifi, .kitchen], photosURLs: [img("jordaan-r1")], availableCount: 1),
                RoomType(id: "p9r2", name: "Garden Studio", maxGuests: 2, bedConfiguration: "1 queen bed", sizeSqm: 32, nightlyRate: 178, freeCancellation: true, cancellationDeadlineDays: 7, breakfastIncluded: false, roomAmenities: [.wifi, .kitchen], photosURLs: [img("jordaan-r2")], availableCount: 2),
            ],
            hostName: "Amsterdam Canal Rentals", checkInTime: "15:00", checkOutTime: "11:00",
            distanceFromCenterKm: 1.2
        ),
        Property(
            id: "p10", name: "Flying Pig Downtown", type: .hostel,
            city: "Amsterdam", neighborhood: "Centrum",
            address: "Nieuwendijk 100, 1012 MR Amsterdam",
            latitude: 52.3771, longitude: 4.8963,
            description: "Legendary backpacker hostel 5 minutes from Centraal Station. In-house bar, smoking lounge, free city maps.",
            imageURLs: [img("pig1"), img("pig2"), img("pig3")],
            amenities: [.wifi, .bar, .nonSmoking],
            rating: 8.1, reviewCount: 6782, starRating: nil,
            roomTypes: [
                RoomType(id: "p10r1", name: "Bed in 8-Bed Dorm", maxGuests: 1, bedConfiguration: "1 bunk bed", sizeSqm: nil, nightlyRate: 38, freeCancellation: true, cancellationDeadlineDays: 1, breakfastIncluded: false, roomAmenities: [.wifi], photosURLs: [img("pig-r1")], availableCount: 12),
                RoomType(id: "p10r2", name: "Private Twin", maxGuests: 2, bedConfiguration: "2 single beds", sizeSqm: 12, nightlyRate: 95, freeCancellation: true, cancellationDeadlineDays: 1, breakfastIncluded: false, roomAmenities: [.wifi], photosURLs: [img("pig-r2")], availableCount: 3),
            ],
            hostName: "Flying Pig Hostels", checkInTime: "15:00", checkOutTime: "10:00",
            distanceFromCenterKm: 0.5
        ),

        // ───────── ISTANBUL ─────────
        Property(
            id: "p11", name: "Sultanahmet Ottoman Suites", type: .hotel,
            city: "Istanbul", neighborhood: "Sultanahmet",
            address: "Akbıyık Cd. No:42, 34122 Fatih/İstanbul",
            latitude: 41.0054, longitude: 28.9798,
            description: "Restored Ottoman mansion 200m from the Blue Mosque. Rooftop breakfast terrace with views of Hagia Sophia and the Bosphorus.",
            imageURLs: [img("sultan1"), img("sultan2"), img("sultan3"), img("sultan4")],
            amenities: [.wifi, .breakfast, .airConditioning, .airportShuttle, .roomService, .nonSmoking, .freeCancellation],
            rating: 9.0, reviewCount: 2934, starRating: 4,
            roomTypes: [
                RoomType(id: "p11r1", name: "Deluxe Double Room", maxGuests: 2, bedConfiguration: "1 king bed", sizeSqm: 24, nightlyRate: 125, freeCancellation: true, cancellationDeadlineDays: 2, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning], photosURLs: [img("sultan-r1")], availableCount: 5),
                RoomType(id: "p11r2", name: "Ottoman Suite with Terrace", maxGuests: 3, bedConfiguration: "1 king + sofa bed", sizeSqm: 48, nightlyRate: 285, freeCancellation: true, cancellationDeadlineDays: 2, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning, .seaView, .roomService], photosURLs: [img("sultan-r2")], availableCount: 1),
            ],
            hostName: "Ottoman Hospitality", checkInTime: "14:00", checkOutTime: "12:00",
            distanceFromCenterKm: 0.4
        ),
        Property(
            id: "p12", name: "Bosphorus View Resort", type: .resort,
            city: "Istanbul", neighborhood: "Beşiktaş",
            address: "Çırağan Cd. No:32, 34349 Beşiktaş/İstanbul",
            latitude: 41.0433, longitude: 29.0144,
            description: "Waterfront resort on the European shore. Private boat dock, hammam, infinity pool facing the Asian side.",
            imageURLs: [img("bosphorus1"), img("bosphorus2"), img("bosphorus3"), img("bosphorus4"), img("bosphorus5")],
            amenities: [.wifi, .pool, .spa, .gym, .seaView, .breakfast, .bar, .roomService, .parking, .airConditioning, .airportShuttle],
            rating: 9.5, reviewCount: 1678, starRating: 5,
            roomTypes: [
                RoomType(id: "p12r1", name: "Bosphorus View Room", maxGuests: 2, bedConfiguration: "1 king bed", sizeSqm: 45, nightlyRate: 480, freeCancellation: true, cancellationDeadlineDays: 5, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning, .seaView], photosURLs: [img("bosphorus-r1")], availableCount: 6),
                RoomType(id: "p12r2", name: "Palace Suite", maxGuests: 4, bedConfiguration: "1 king + 2 singles", sizeSqm: 120, nightlyRate: 1450, freeCancellation: true, cancellationDeadlineDays: 14, breakfastIncluded: true, roomAmenities: [.wifi, .airConditioning, .seaView, .roomService, .spa], photosURLs: [img("bosphorus-r2")], availableCount: 1),
            ],
            hostName: "Bosphorus Resorts", checkInTime: "15:00", checkOutTime: "12:00",
            distanceFromCenterKm: 5.2
        ),
    ]

    // MARK: - Reviews (tied to existing bookings for verified-stay)

    static let reviews: [Review] = [
        Review(id: "rv1", propertyId: "p1", bookingId: "bk-past-1", authorName: "Emma Watson", authorCountry: "United Kingdom", rating: 9.5, title: "Magical location in old Lisbon", body: "The rooftop terrace at sunset is unforgettable. Staff arranged a fado dinner for us. Room was small but beautifully decorated with original tiles.", stayDate: .now.addingTimeInterval(-60*86400), createdAt: .now.addingTimeInterval(-55*86400), roomTypeName: "Superior Room with River View", nights: 3, hostReply: "Thank you Emma! We're so glad you enjoyed the fado evening."),
        Review(id: "rv2", propertyId: "p1", bookingId: "bk-past-2", authorName: "Marco Rossi", authorCountry: "Italy", rating: 8.8, title: "Great breakfast, steep hills", body: "Excellent breakfast spread. Be prepared for the climb up from the tram stop – not ideal with heavy luggage. AC worked perfectly in the August heat.", stayDate: .now.addingTimeInterval(-120*86400), createdAt: .now.addingTimeInterval(-115*86400), roomTypeName: "Classic Double Room", nights: 4, hostReply: nil),
        Review(id: "rv3", propertyId: "p1", bookingId: "bk-past-3", authorName: "Yuki Tanaka", authorCountry: "Japan", rating: 9.2, title: "Authentic and elegant", body: "Every detail was considered. The building's history is visible everywhere. We heard fado music drifting up from the street at night — atmospheric, not noisy.", stayDate: .now.addingTimeInterval(-200*86400), createdAt: .now.addingTimeInterval(-195*86400), roomTypeName: "Junior Suite", nights: 2, hostReply: nil),
        Review(id: "rv4", propertyId: "p6", bookingId: "bk-past-4", authorName: "Sophie Martin", authorCountry: "France", rating: 9.0, title: "Rooftop pool is the highlight", body: "Small but perfectly formed. The plunge pool on the roof was exactly what we needed after walking Barcelona all day. Breakfast was fresh and varied.", stayDate: .now.addingTimeInterval(-45*86400), createdAt: .now.addingTimeInterval(-40*86400), roomTypeName: "Balcony Room", nights: 5, hostReply: "Merci Sophie!"),
        Review(id: "rv5", propertyId: "p11", bookingId: "bk-past-5", authorName: "Ahmed Hassan", authorCountry: "Egypt", rating: 9.3, title: "Best breakfast view in Istanbul", body: "Waking up to call to prayer and then having breakfast looking at both Hagia Sophia and Blue Mosque — unbeatable. Room was spotless, staff very helpful with restaurant recommendations.", stayDate: .now.addingTimeInterval(-30*86400), createdAt: .now.addingTimeInterval(-25*86400), roomTypeName: "Deluxe Double Room", nights: 4, hostReply: "Teşekkürler Ahmed, we hope to welcome you back!"),
    ]

    // MARK: - User

    static let currentUser = UserProfile(
        displayName: "Alex Morgan",
        email: "alex.morgan@example.com",
        phone: "+1 555 123 4567",
        nationality: "United States",
        memberSince: Calendar.current.date(byAdding: .year, value: -2, to: .now)!,
        avatarURL: img("avatar-alex", 200, 200)
    )
}
