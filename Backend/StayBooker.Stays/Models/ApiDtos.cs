namespace StayBooker.Stays.Models;

// DTOs match the iOS Codable structs 1:1.
// Keep field names camelCase (System.Text.Json default) to match Swift JSONDecoder.

public record PropertyDto(
    string Id,
    string Name,
    string Type,
    string City,
    string Neighborhood,
    string Address,
    double Latitude,
    double Longitude,
    string Description,
    List<string> ImageURLs,
    List<string> Amenities,
    double Rating,
    int ReviewCount,
    int? StarRating,
    List<RoomTypeDto> RoomTypes,
    string HostName,
    string CheckInTime,
    string CheckOutTime,
    double DistanceFromCenterKm
);

public record RoomTypeDto(
    string Id,
    string Name,
    int MaxGuests,
    string BedConfiguration,
    int? SizeSqm,
    decimal NightlyRate,
    bool FreeCancellation,
    int? CancellationDeadlineDays,
    bool BreakfastIncluded,
    List<string> RoomAmenities,
    List<string> PhotosURLs,
    int AvailableCount
);

public record SearchRequest(
    string? Destination,
    DateTime? CheckIn,
    DateTime? CheckOut,
    int Adults = 2,
    int Children = 0,
    int Rooms = 1,
    List<string>? Types = null,
    List<string>? Amenities = null,
    double MinRating = 0,
    decimal MinPrice = 0,
    decimal MaxPrice = 100000,
    string Sort = "recommended" // recommended|priceLowToHigh|priceHighToLow|ratingHighToLow|distanceFromCenter
);

public record CreateBookingRequest(
    string PropertyId,
    string RoomTypeId,
    DateTime CheckIn,
    DateTime CheckOut,
    int Adults,
    int Children,
    int Rooms,
    GuestDto Guest
);

public record GuestDto(
    string FirstName,
    string LastName,
    string Email,
    string Phone,
    string SpecialRequests
);

public record BookingDto(
    string Id,
    string Reference,
    string PropertyId,
    string PropertyName,
    string? PropertyImageURL,
    string City,
    string RoomTypeId,
    string RoomTypeName,
    DateTime CheckIn,
    DateTime CheckOut,
    int Adults,
    int Children,
    int Rooms,
    GuestDto Guest,
    decimal NightlyRate,
    decimal TaxesAndFees,
    string Status,
    DateTime CreatedAt
);

public record CreateReviewRequest(
    string BookingId,
    string PropertyId,
    double Rating,
    string Title,
    string Body
);

public record ReviewDto(
    string Id,
    string PropertyId,
    string BookingId,
    string AuthorName,
    string? AuthorCountry,
    double Rating,
    string Title,
    string Body,
    DateTime StayDate,
    DateTime CreatedAt,
    string RoomTypeName,
    int Nights,
    string? HostReply
);

public record SendMessageRequest(string PropertyId, string Body);

public record MessageDto(string Id, bool FromGuest, string Body, DateTime SentAt, bool Read);

public record ThreadDto(
    string Id,
    string PropertyId,
    string PropertyName,
    string? PropertyImageURL,
    string HostName,
    List<MessageDto> Messages
);
