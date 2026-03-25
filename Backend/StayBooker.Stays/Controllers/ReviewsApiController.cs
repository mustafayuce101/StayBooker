using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using StayBooker.Stays.Indexes;
using StayBooker.Stays.Models;
using StayBooker.Stays.Services;
using YesSql;

namespace StayBooker.Stays.Controllers;

[ApiController]
[Route("api/reviews")]
[IgnoreAntiforgeryToken]
public class ReviewsApiController : ControllerBase
{
    private readonly ISession _session;

    public ReviewsApiController(ISession session) => _session = session;

    private string CurrentUserId =>
        User?.FindFirstValue(ClaimTypes.NameIdentifier)
        ?? Request.Headers["X-User-Id"].FirstOrDefault()
        ?? "anon";

    [HttpGet]
    public async Task<ActionResult<List<ReviewDto>>> List([FromQuery] string propertyId)
    {
        var reviews = await _session.Query<ReviewRecord, ReviewIndex>()
            .Where(r => r.PropertyContentItemId == propertyId
                     && r.Moderation == (int)ModerationStatus.Approved)
            .OrderByDescending(r => r.CreatedAt)
            .ListAsync();
        return Ok(reviews.Select(PropertyMapper.MapReview).ToList());
    }

    /// <summary>
    /// Verified-stay enforcement: the booking referenced must exist, belong to the
    /// caller, be for the same property, and have status = Completed.
    /// </summary>
    [HttpPost]
    public async Task<ActionResult<ReviewDto>> Create([FromBody] CreateReviewRequest req)
    {
        if (!long.TryParse(req.BookingId, out var bookingId))
            return BadRequest(new { error = "invalid bookingId" });

        var booking = await _session.GetAsync<BookingRecord>(bookingId);

        if (booking is null)
            return BadRequest(new { error = "booking not found" });
        if (booking.UserId != CurrentUserId)
            return Forbid();
        if (booking.PropertyContentItemId != req.PropertyId)
            return BadRequest(new { error = "booking is for a different property" });
        if (booking.Status != BookingStatus.Completed)
            return BadRequest(new { error = "reviews are only allowed after a completed stay" });

        // One review per booking
        var existing = await _session.Query<ReviewRecord, ReviewIndex>()
            .Where(r => r.BookingId == bookingId)
            .FirstOrDefaultAsync();
        if (existing is not null)
            return Conflict(new { error = "a review for this booking already exists" });

        var review = new ReviewRecord
        {
            PropertyContentItemId = req.PropertyId,
            BookingId = bookingId,
            UserId = CurrentUserId,
            AuthorName = $"{booking.GuestFirstName} {booking.GuestLastName}".Trim(),
            Rating = Math.Clamp(req.Rating, 1, 10),
            Title = req.Title,
            Body = req.Body,
            StayDate = booking.CheckIn,
            CreatedAt = DateTime.UtcNow,
            RoomTypeName = booking.RoomTypeName,
            Nights = booking.Nights,
            Moderation = ModerationStatus.Pending  // admin approves in CMS
        };

        await _session.SaveAsync(review);
        await _session.SaveChangesAsync();
        return CreatedAtAction(nameof(List), new { propertyId = req.PropertyId },
            PropertyMapper.MapReview(review));
    }
}

// ─── Favorites ─────────────────────────────────────────────────────────────

[ApiController]
[Route("api/favorites")]
[IgnoreAntiforgeryToken]
public class FavoritesApiController : ControllerBase
{
    private readonly ISession _session;
    public FavoritesApiController(ISession session) => _session = session;

    private string CurrentUserId =>
        User?.FindFirstValue(ClaimTypes.NameIdentifier)
        ?? Request.Headers["X-User-Id"].FirstOrDefault()
        ?? "anon";

    [HttpGet]
    public async Task<ActionResult<List<string>>> List()
    {
        var favs = await _session.Query<FavoriteRecord, FavoriteIndex>()
            .Where(f => f.UserId == CurrentUserId)
            .ListAsync();
        return Ok(favs.Select(f => f.PropertyContentItemId).ToList());
    }

    [HttpPost("{propertyId}")]
    public async Task<IActionResult> Toggle(string propertyId)
    {
        var existing = await _session.Query<FavoriteRecord, FavoriteIndex>()
            .Where(f => f.UserId == CurrentUserId && f.PropertyContentItemId == propertyId)
            .FirstOrDefaultAsync();

        if (existing is not null)
        {
            _session.Delete(existing);
            await _session.SaveChangesAsync();
            return Ok(new { favorited = false });
        }

        await _session.SaveAsync(new FavoriteRecord
        {
            UserId = CurrentUserId,
            PropertyContentItemId = propertyId,
            CreatedAt = DateTime.UtcNow
        });
        await _session.SaveChangesAsync();
        return Ok(new { favorited = true });
    }
}

// ─── Messages ──────────────────────────────────────────────────────────────

[ApiController]
[Route("api/messages")]
[IgnoreAntiforgeryToken]
public class MessagesApiController : ControllerBase
{
    private readonly ISession _session;
    public MessagesApiController(ISession session) => _session = session;

    private string CurrentUserId =>
        User?.FindFirstValue(ClaimTypes.NameIdentifier)
        ?? Request.Headers["X-User-Id"].FirstOrDefault()
        ?? "anon";

    [HttpGet]
    public async Task<ActionResult<List<ThreadDto>>> List()
    {
        var threads = await _session.Query<MessageThreadRecord, ThreadIndex>()
            .Where(t => t.UserId == CurrentUserId)
            .OrderByDescending(t => t.LastMessageAt)
            .ListAsync();
        return Ok(threads.Select(MapThread).ToList());
    }

    [HttpGet("{propertyId}")]
    public async Task<ActionResult<ThreadDto>> Get(string propertyId)
    {
        var thread = await _session.Query<MessageThreadRecord, ThreadIndex>()
            .Where(t => t.UserId == CurrentUserId && t.PropertyContentItemId == propertyId)
            .FirstOrDefaultAsync();
        return thread is null ? NotFound() : Ok(MapThread(thread));
    }

    [HttpPost]
    public async Task<ActionResult<MessageDto>> Send([FromBody] SendMessageRequest req)
    {
        var thread = await _session.Query<MessageThreadRecord, ThreadIndex>()
            .Where(t => t.UserId == CurrentUserId && t.PropertyContentItemId == req.PropertyId)
            .FirstOrDefaultAsync();

        var msg = new MessageRecord { FromGuest = true, Body = req.Body, SentAt = DateTime.UtcNow, Read = true };

        if (thread is null)
        {
            thread = new MessageThreadRecord
            {
                UserId = CurrentUserId,
                PropertyContentItemId = req.PropertyId,
                PropertyName = "",
                HostName = "",
                Messages = new() { msg },
                LastMessageAt = msg.SentAt
            };
        }
        else
        {
            thread.Messages.Add(msg);
            thread.LastMessageAt = msg.SentAt;
        }

        await _session.SaveAsync(thread);
        await _session.SaveChangesAsync();
        return Ok(new MessageDto(msg.Id, msg.FromGuest, msg.Body, msg.SentAt, msg.Read));
    }

    private static ThreadDto MapThread(MessageThreadRecord t) => new(
        Id: t.Id.ToString(),
        PropertyId: t.PropertyContentItemId,
        PropertyName: t.PropertyName,
        PropertyImageURL: null,
        HostName: t.HostName,
        Messages: t.Messages.Select(m => new MessageDto(m.Id, m.FromGuest, m.Body, m.SentAt, m.Read)).ToList()
    );
}
