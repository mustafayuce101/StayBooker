namespace StayBooker.Stays.Models;

/// <summary>
/// Bookings are NOT content items — they're transactional records stored via YesSql.
/// Content items are for editorial/CMS-managed data; bookings are high-volume
/// operational data that need efficient querying by user/property/date.
/// </summary>
public class BookingRecord
{
    public long Id { get; set; }
    public string Reference { get; set; } = "";       // SB-XXXXXX
    public string UserId { get; set; } = "";           // OrchardCore user id
    public string PropertyContentItemId { get; set; } = "";
    public string PropertyName { get; set; } = "";     // denormalised for listing
    public string City { get; set; } = "";
    public string RoomTypeContentItemId { get; set; } = "";
    public string RoomTypeName { get; set; } = "";
    public DateTime CheckIn { get; set; }
    public DateTime CheckOut { get; set; }
    public int Adults { get; set; }
    public int Children { get; set; }
    public int Rooms { get; set; }
    public string GuestFirstName { get; set; } = "";
    public string GuestLastName { get; set; } = "";
    public string GuestEmail { get; set; } = "";
    public string GuestPhone { get; set; } = "";
    public string SpecialRequests { get; set; } = "";
    public decimal NightlyRate { get; set; }
    public decimal TaxesAndFees { get; set; }
    public BookingStatus Status { get; set; } = BookingStatus.Pending;
    public DateTime CreatedAt { get; set; }

    public int Nights => Math.Max(1, (CheckOut.Date - CheckIn.Date).Days);
    public decimal Subtotal => NightlyRate * Nights * Rooms;
    public decimal Total => Subtotal + TaxesAndFees;
}

public enum BookingStatus { Pending, Confirmed, Completed, Cancelled }

/// <summary>
/// Reviews — gated by BookingRecord.Status == Completed.
/// Stored as YesSql documents but also surfaced in admin for moderation.
/// </summary>
public class ReviewRecord
{
    public long Id { get; set; }
    public string PropertyContentItemId { get; set; } = "";
    public long BookingId { get; set; }               // FK enforces verified-stay
    public string UserId { get; set; } = "";
    public string AuthorName { get; set; } = "";
    public string? AuthorCountry { get; set; }
    public double Rating { get; set; }                // 0–10
    public string Title { get; set; } = "";
    public string Body { get; set; } = "";
    public DateTime StayDate { get; set; }
    public DateTime CreatedAt { get; set; }
    public string RoomTypeName { get; set; } = "";
    public int Nights { get; set; }
    public string? HostReply { get; set; }
    public ModerationStatus Moderation { get; set; } = ModerationStatus.Pending;
}

public enum ModerationStatus { Pending, Approved, Rejected }

public class FavoriteRecord
{
    public long Id { get; set; }
    public string UserId { get; set; } = "";
    public string PropertyContentItemId { get; set; } = "";
    public DateTime CreatedAt { get; set; }
}

public class MessageThreadRecord
{
    public long Id { get; set; }
    public string UserId { get; set; } = "";
    public string PropertyContentItemId { get; set; } = "";
    public string PropertyName { get; set; } = "";
    public string HostName { get; set; } = "";
    public List<MessageRecord> Messages { get; set; } = new();
    public DateTime LastMessageAt { get; set; }
}

public class MessageRecord
{
    public string Id { get; set; } = Guid.NewGuid().ToString("N");
    public bool FromGuest { get; set; }
    public string Body { get; set; } = "";
    public DateTime SentAt { get; set; }
    public bool Read { get; set; }
}
