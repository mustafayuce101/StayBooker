using OrchardCore.ContentManagement;

namespace StayBooker.Stays.Models;

/// <summary>
/// Attached to the "StayProperty" content type. Fields managed via CMS admin.
/// Complex fields (Media gallery, Amenity/City taxonomies, Room bag) are attached
/// in the migration as ContentFields — this class holds the scalar data.
/// </summary>
public class StayPropertyPart : ContentPart
{
    public string PropertyType { get; set; } = "hotel"; // hotel|apartment|hostel|villa|resort|guesthouse
    public string City { get; set; } = "";
    public string Neighborhood { get; set; } = "";
    public string Address { get; set; } = "";
    public double Latitude { get; set; }
    public double Longitude { get; set; }
    public string Description { get; set; } = "";
    public double Rating { get; set; }             // aggregated 0–10
    public int ReviewCount { get; set; }
    public int? StarRating { get; set; }           // official hotel stars
    public string HostName { get; set; } = "";
    public string CheckInTime { get; set; } = "15:00";
    public string CheckOutTime { get; set; } = "11:00";
    public double DistanceFromCenterKm { get; set; }

    // Stored as comma-separated; editable via custom driver or taxonomy field.
    // Keeping it simple: string list. Taxonomy version is in the migration for
    // richer admin UX later.
    public List<string> Amenities { get; set; } = new();
}

/// <summary>
/// Attached to "RoomType" content type — lives inside a BagPart on StayProperty.
/// One property → many room types.
/// </summary>
public class RoomTypePart : ContentPart
{
    public int MaxGuests { get; set; } = 2;
    public string BedConfiguration { get; set; } = "";
    public int? SizeSqm { get; set; }
    public decimal NightlyRate { get; set; }
    public bool FreeCancellation { get; set; }
    public int? CancellationDeadlineDays { get; set; }
    public bool BreakfastIncluded { get; set; }
    public int AvailableCount { get; set; } = 1;
    public List<string> RoomAmenities { get; set; } = new();
}

/// <summary>
/// Calendar-style availability override. One entry = one date range with price/inventory.
/// Attached as a BagPart on RoomType for property managers to set seasonal pricing.
/// </summary>
public class AvailabilityWindowPart : ContentPart
{
    public DateTime From { get; set; }
    public DateTime To { get; set; }
    public decimal? OverrideNightlyRate { get; set; }  // null = use base rate
    public int AvailableCount { get; set; }
    public bool Closed { get; set; }                   // blackout
}
