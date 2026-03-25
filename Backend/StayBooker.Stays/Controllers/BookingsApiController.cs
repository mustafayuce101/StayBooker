using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using OrchardCore.ContentManagement;
using StayBooker.Stays.Indexes;
using StayBooker.Stays.Models;
using StayBooker.Stays.Services;
using YesSql;

namespace StayBooker.Stays.Controllers;

[ApiController]
[Route("api/bookings")]
[IgnoreAntiforgeryToken]
public class BookingsApiController : ControllerBase
{
    private readonly ISession _session;
    private readonly IContentManager _content;
    private readonly PropertyMapper _mapper;
    private static readonly Random _rng = new();

    public BookingsApiController(ISession session, IContentManager content, PropertyMapper mapper)
    {
        _session = session;
        _content = content;
        _mapper = mapper;
    }

    private string CurrentUserId =>
        User?.FindFirstValue(ClaimTypes.NameIdentifier)
        ?? Request.Headers["X-User-Id"].FirstOrDefault()
        ?? "anon";

    [HttpPost]
    public async Task<ActionResult<BookingDto>> Create([FromBody] CreateBookingRequest req)
    {
        if (req.CheckOut <= req.CheckIn)
            return BadRequest(new { error = "checkOut must be after checkIn" });

        var property = await _content.GetAsync(req.PropertyId, VersionOptions.Published);
        var propDto = _mapper.Map(property);
        if (propDto is null)
            return NotFound(new { error = "property not found" });

        var room = propDto.RoomTypes.FirstOrDefault(r => r.Id == req.RoomTypeId);
        if (room is null)
            return NotFound(new { error = "room type not found" });

        // Availability check: count overlapping confirmed bookings for this room
        var overlapping = await _session.Query<BookingRecord, BookingIndex>()
            .Where(b => b.PropertyContentItemId == req.PropertyId
                     && b.Status == (int)BookingStatus.Confirmed
                     && b.CheckIn < req.CheckOut
                     && b.CheckOut > req.CheckIn)
            .ListAsync();
        var takenRooms = overlapping
            .Where(b => b.RoomTypeContentItemId == req.RoomTypeId)
            .Sum(b => b.Rooms);
        if (takenRooms + req.Rooms > room.AvailableCount)
            return Conflict(new { error = "not enough rooms available for selected dates" });

        var nights = Math.Max(1, (req.CheckOut.Date - req.CheckIn.Date).Days);
        var subtotal = room.NightlyRate * nights * req.Rooms;

        var booking = new BookingRecord
        {
            Reference = GenerateRef(),
            UserId = CurrentUserId,
            PropertyContentItemId = req.PropertyId,
            PropertyName = propDto.Name,
            City = propDto.City,
            RoomTypeContentItemId = req.RoomTypeId,
            RoomTypeName = room.Name,
            CheckIn = req.CheckIn.Date,
            CheckOut = req.CheckOut.Date,
            Adults = req.Adults,
            Children = req.Children,
            Rooms = req.Rooms,
            GuestFirstName = req.Guest.FirstName,
            GuestLastName = req.Guest.LastName,
            GuestEmail = req.Guest.Email,
            GuestPhone = req.Guest.Phone,
            SpecialRequests = req.Guest.SpecialRequests,
            NightlyRate = room.NightlyRate,
            TaxesAndFees = Math.Round(subtotal * 0.12m, 2),
            Status = BookingStatus.Confirmed,
            CreatedAt = DateTime.UtcNow
        };

        await _session.SaveAsync(booking);
        await _session.SaveChangesAsync();

        var imageUrl = propDto.ImageURLs.FirstOrDefault();
        return CreatedAtAction(nameof(Get), new { id = booking.Id },
            PropertyMapper.MapBooking(booking, imageUrl));
    }

    [HttpGet]
    public async Task<ActionResult<List<BookingDto>>> List()
    {
        var bookings = await _session.Query<BookingRecord, BookingIndex>()
            .Where(b => b.UserId == CurrentUserId)
            .OrderByDescending(b => b.CreatedAt)
            .ListAsync();
        return Ok(bookings.Select(b => PropertyMapper.MapBooking(b)).ToList());
    }

    [HttpGet("{id:long}")]
    public async Task<ActionResult<BookingDto>> Get(long id)
    {
        var booking = await _session.GetAsync<BookingRecord>(id);
        if (booking is null || booking.UserId != CurrentUserId) return NotFound();
        return Ok(PropertyMapper.MapBooking(booking));
    }

    [HttpPost("{id:long}/cancel")]
    public async Task<IActionResult> Cancel(long id)
    {
        var booking = await _session.GetAsync<BookingRecord>(id);
        if (booking is null || booking.UserId != CurrentUserId) return NotFound();
        if (booking.Status == BookingStatus.Completed)
            return BadRequest(new { error = "cannot cancel a completed booking" });

        booking.Status = BookingStatus.Cancelled;
        await _session.SaveAsync(booking);
        await _session.SaveChangesAsync();
        return Ok(PropertyMapper.MapBooking(booking));
    }

    private static string GenerateRef()
    {
        const string chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        return "SB-" + new string(Enumerable.Range(0, 6).Select(_ => chars[_rng.Next(chars.Length)]).ToArray());
    }
}
