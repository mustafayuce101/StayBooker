namespace StayBooker.Stays.ViewModels;

// These back the admin editor forms. One VM per ContentPart driver.
// Amenities are flattened to CSV for a single <input> — quick to edit,
// swap to taxonomy picker later if UX demands it.

public class StayPropertyPartViewModel
{
    public string PropertyType { get; set; } = "hotel";
    public string City { get; set; } = "";
    public string Neighborhood { get; set; } = "";
    public string Address { get; set; } = "";
    public double Latitude { get; set; }
    public double Longitude { get; set; }
    public string Description { get; set; } = "";
    public double Rating { get; set; }
    public int ReviewCount { get; set; }
    public int? StarRating { get; set; }
    public string HostName { get; set; } = "";
    public string CheckInTime { get; set; } = "15:00";
    public string CheckOutTime { get; set; } = "11:00";
    public double DistanceFromCenterKm { get; set; }
    public string? AmenitiesCsv { get; set; }
}

public class RoomTypePartViewModel
{
    public int MaxGuests { get; set; } = 2;
    public string BedConfiguration { get; set; } = "";
    public int? SizeSqm { get; set; }
    public decimal NightlyRate { get; set; }
    public bool FreeCancellation { get; set; }
    public int? CancellationDeadlineDays { get; set; }
    public bool BreakfastIncluded { get; set; }
    public int AvailableCount { get; set; } = 1;
    public string? RoomAmenitiesCsv { get; set; }
}

public class AvailabilityWindowPartViewModel
{
    public DateTime From { get; set; }
    public DateTime To { get; set; }
    public decimal? OverrideNightlyRate { get; set; }
    public int AvailableCount { get; set; }
    public bool Closed { get; set; }
}
