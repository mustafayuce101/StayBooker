using OrchardCore.ContentManagement;
using StayBooker.Stays.Models;
using YesSql.Indexes;

namespace StayBooker.Stays.Indexes;

/// <summary>
/// Index over StayProperty content items — enables filtering by city/type/rating/price
/// in SQL instead of loading all documents into memory.
/// </summary>
public class StayPropertyIndex : MapIndex
{
    public string ContentItemId { get; set; } = "";
    public string PropertyType { get; set; } = "";
    public string City { get; set; } = "";
    public string Neighborhood { get; set; } = "";
    public double Rating { get; set; }
    public int ReviewCount { get; set; }
    public decimal LowestNightlyRate { get; set; }
    public double DistanceFromCenterKm { get; set; }
    public bool Published { get; set; }
}

public class StayPropertyIndexProvider : IndexProvider<ContentItem>
{
    public override void Describe(DescribeContext<ContentItem> context)
    {
        context.For<StayPropertyIndex>()
            .When(ci => ci.Has<StayPropertyPart>())
            .Map(ci =>
            {
                var part = ci.As<StayPropertyPart>();
                if (part is null) return null!;

                // Compute lowest room rate from the BagPart
                decimal lowest = 0;
                var bag = ci.Content.RoomTypes?.ContentItems as IEnumerable<dynamic>;
                if (bag is not null)
                {
                    var rates = new List<decimal>();
                    foreach (var room in bag)
                    {
                        decimal rate = room.RoomTypePart?.NightlyRate ?? 0;
                        if (rate > 0) rates.Add(rate);
                    }
                    if (rates.Count > 0) lowest = rates.Min();
                }

                return new StayPropertyIndex
                {
                    ContentItemId = ci.ContentItemId,
                    PropertyType = part.PropertyType,
                    City = part.City,
                    Neighborhood = part.Neighborhood,
                    Rating = part.Rating,
                    ReviewCount = part.ReviewCount,
                    LowestNightlyRate = lowest,
                    DistanceFromCenterKm = part.DistanceFromCenterKm,
                    Published = ci.Published
                };
            });
    }
}

// ─── Booking indexes ──────────────────────────────────────────────────────

public class BookingIndex : MapIndex
{
    public long BookingId { get; set; }
    public string Reference { get; set; } = "";
    public string UserId { get; set; } = "";
    public string PropertyContentItemId { get; set; } = "";
    public DateTime CheckIn { get; set; }
    public DateTime CheckOut { get; set; }
    public int Status { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class BookingIndexProvider : IndexProvider<BookingRecord>
{
    public override void Describe(DescribeContext<BookingRecord> context)
    {
        context.For<BookingIndex>().Map(b => new BookingIndex
        {
            BookingId = b.Id,
            Reference = b.Reference,
            UserId = b.UserId,
            PropertyContentItemId = b.PropertyContentItemId,
            CheckIn = b.CheckIn,
            CheckOut = b.CheckOut,
            Status = (int)b.Status,
            CreatedAt = b.CreatedAt
        });
    }
}

// ─── Review indexes ───────────────────────────────────────────────────────

public class ReviewIndex : MapIndex
{
    public long ReviewId { get; set; }
    public string PropertyContentItemId { get; set; } = "";
    public long BookingId { get; set; }
    public string UserId { get; set; } = "";
    public double Rating { get; set; }
    public int Moderation { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class ReviewIndexProvider : IndexProvider<ReviewRecord>
{
    public override void Describe(DescribeContext<ReviewRecord> context)
    {
        context.For<ReviewIndex>().Map(r => new ReviewIndex
        {
            ReviewId = r.Id,
            PropertyContentItemId = r.PropertyContentItemId,
            BookingId = r.BookingId,
            UserId = r.UserId,
            Rating = r.Rating,
            Moderation = (int)r.Moderation,
            CreatedAt = r.CreatedAt
        });
    }
}

// ─── Favorite / Thread indexes ────────────────────────────────────────────

public class FavoriteIndex : MapIndex
{
    public string UserId { get; set; } = "";
    public string PropertyContentItemId { get; set; } = "";
}

public class FavoriteIndexProvider : IndexProvider<FavoriteRecord>
{
    public override void Describe(DescribeContext<FavoriteRecord> context)
    {
        context.For<FavoriteIndex>().Map(f => new FavoriteIndex
        {
            UserId = f.UserId,
            PropertyContentItemId = f.PropertyContentItemId
        });
    }
}

public class ThreadIndex : MapIndex
{
    public string UserId { get; set; } = "";
    public string PropertyContentItemId { get; set; } = "";
    public DateTime LastMessageAt { get; set; }
}

public class ThreadIndexProvider : IndexProvider<MessageThreadRecord>
{
    public override void Describe(DescribeContext<MessageThreadRecord> context)
    {
        context.For<ThreadIndex>().Map(t => new ThreadIndex
        {
            UserId = t.UserId,
            PropertyContentItemId = t.PropertyContentItemId,
            LastMessageAt = t.LastMessageAt
        });
    }
}
