using OrchardCore.ContentManagement;
using OrchardCore.Media;
using StayBooker.Stays.Models;

namespace StayBooker.Stays.Services;

/// <summary>
/// Translates ContentItem → DTO. Single place to adapt CMS shape to API contract.
/// </summary>
public class PropertyMapper
{
    private readonly IMediaFileStore _media;

    public PropertyMapper(IMediaFileStore media) => _media = media;

    public PropertyDto? Map(ContentItem? ci)
    {
        if (ci is null) return null;
        var part = ci.As<StayPropertyPart>();
        if (part is null) return null;

        // Gallery (MediaField attached as a part named "Gallery")
        var gallery = new List<string>();
        var paths = ci.Content.Gallery?.Paths as IEnumerable<dynamic>;
        if (paths is not null)
        {
            foreach (string p in paths)
                gallery.Add(_media.MapPathToPublicUrl(p));
        }

        // Rooms from BagPart
        var rooms = new List<RoomTypeDto>();
        var bag = ci.Content.RoomTypes?.ContentItems as IEnumerable<dynamic>;
        if (bag is not null)
        {
            foreach (var roomItem in bag)
            {
                string roomId = roomItem.ContentItemId;
                string roomName = roomItem.TitlePart?.Title ?? roomItem.DisplayText ?? "Room";
                var rp = roomItem.RoomTypePart;
                if (rp is null) continue;

                var roomAmenities = new List<string>();
                if (rp.RoomAmenities is IEnumerable<dynamic> ra)
                    foreach (string a in ra) roomAmenities.Add(a);

                rooms.Add(new RoomTypeDto(
                    Id: roomId,
                    Name: roomName,
                    MaxGuests: (int)(rp.MaxGuests ?? 2),
                    BedConfiguration: (string)(rp.BedConfiguration ?? ""),
                    SizeSqm: rp.SizeSqm is null ? null : (int?)rp.SizeSqm,
                    NightlyRate: (decimal)(rp.NightlyRate ?? 0),
                    FreeCancellation: (bool)(rp.FreeCancellation ?? false),
                    CancellationDeadlineDays: rp.CancellationDeadlineDays is null ? null : (int?)rp.CancellationDeadlineDays,
                    BreakfastIncluded: (bool)(rp.BreakfastIncluded ?? false),
                    RoomAmenities: roomAmenities,
                    PhotosURLs: new(),
                    AvailableCount: (int)(rp.AvailableCount ?? 1)
                ));
            }
        }

        return new PropertyDto(
            Id: ci.ContentItemId,
            Name: ci.DisplayText ?? "",
            Type: part.PropertyType,
            City: part.City,
            Neighborhood: part.Neighborhood,
            Address: part.Address,
            Latitude: part.Latitude,
            Longitude: part.Longitude,
            Description: part.Description,
            ImageURLs: gallery,
            Amenities: part.Amenities,
            Rating: part.Rating,
            ReviewCount: part.ReviewCount,
            StarRating: part.StarRating,
            RoomTypes: rooms,
            HostName: part.HostName,
            CheckInTime: part.CheckInTime,
            CheckOutTime: part.CheckOutTime,
            DistanceFromCenterKm: part.DistanceFromCenterKm
        );
    }

    public static BookingDto MapBooking(BookingRecord b, string? imageUrl = null) => new(
        Id: b.Id.ToString(),
        Reference: b.Reference,
        PropertyId: b.PropertyContentItemId,
        PropertyName: b.PropertyName,
        PropertyImageURL: imageUrl,
        City: b.City,
        RoomTypeId: b.RoomTypeContentItemId,
        RoomTypeName: b.RoomTypeName,
        CheckIn: b.CheckIn,
        CheckOut: b.CheckOut,
        Adults: b.Adults,
        Children: b.Children,
        Rooms: b.Rooms,
        Guest: new GuestDto(b.GuestFirstName, b.GuestLastName, b.GuestEmail, b.GuestPhone, b.SpecialRequests),
        NightlyRate: b.NightlyRate,
        TaxesAndFees: b.TaxesAndFees,
        Status: b.Status.ToString().ToLowerInvariant(),
        CreatedAt: b.CreatedAt
    );

    public static ReviewDto MapReview(ReviewRecord r) => new(
        Id: r.Id.ToString(),
        PropertyId: r.PropertyContentItemId,
        BookingId: r.BookingId.ToString(),
        AuthorName: r.AuthorName,
        AuthorCountry: r.AuthorCountry,
        Rating: r.Rating,
        Title: r.Title,
        Body: r.Body,
        StayDate: r.StayDate,
        CreatedAt: r.CreatedAt,
        RoomTypeName: r.RoomTypeName,
        Nights: r.Nights,
        HostReply: r.HostReply
    );
}
