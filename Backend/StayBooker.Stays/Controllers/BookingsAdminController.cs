using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OrchardCore.Admin;
using StayBooker.Stays.Indexes;
using StayBooker.Stays.Models;
using YesSql;

namespace StayBooker.Stays.Controllers;

[Admin]
public class BookingsAdminController : Controller
{
    private readonly ISession _session;
    private readonly IAuthorizationService _auth;

    public BookingsAdminController(ISession session, IAuthorizationService auth)
    {
        _session = session;
        _auth = auth;
    }

    [HttpGet]
    public async Task<IActionResult> Index(string? status, string? propertyId)
    {
        if (!await _auth.AuthorizeAsync(User, StayPermissions.ManageBookings))
            return Forbid();

        var query = _session.Query<BookingRecord, BookingIndex>();

        if (!string.IsNullOrEmpty(status) && Enum.TryParse<BookingStatus>(status, true, out var s))
            query = query.Where(b => b.Status == (int)s);
        if (!string.IsNullOrEmpty(propertyId))
            query = query.Where(b => b.PropertyContentItemId == propertyId);

        var bookings = await query.OrderByDescending(b => b.CreatedAt).Take(200).ListAsync();
        ViewData["StatusFilter"] = status;
        return View(bookings.ToList());
    }

    [HttpPost]
    public async Task<IActionResult> UpdateStatus(long id, BookingStatus status)
    {
        if (!await _auth.AuthorizeAsync(User, StayPermissions.ManageBookings))
            return Forbid();

        var booking = await _session.GetAsync<BookingRecord>(id);
        if (booking is null) return NotFound();

        booking.Status = status;
        await _session.SaveAsync(booking);
        await _session.SaveChangesAsync();
        return RedirectToAction(nameof(Index));
    }
}

[Admin]
public class ReviewsAdminController : Controller
{
    private readonly ISession _session;
    private readonly IAuthorizationService _auth;

    public ReviewsAdminController(ISession session, IAuthorizationService auth)
    {
        _session = session;
        _auth = auth;
    }

    [HttpGet]
    public async Task<IActionResult> Index(string moderation = "Pending")
    {
        if (!await _auth.AuthorizeAsync(User, StayPermissions.ModerateReviews))
            return Forbid();

        Enum.TryParse<ModerationStatus>(moderation, true, out var m);
        var reviews = await _session.Query<ReviewRecord, ReviewIndex>()
            .Where(r => r.Moderation == (int)m)
            .OrderByDescending(r => r.CreatedAt)
            .Take(200).ListAsync();

        ViewData["ModerationFilter"] = moderation;
        return View(reviews.ToList());
    }

    [HttpPost]
    public async Task<IActionResult> Moderate(long id, ModerationStatus status, string? hostReply)
    {
        if (!await _auth.AuthorizeAsync(User, StayPermissions.ModerateReviews))
            return Forbid();

        var review = await _session.GetAsync<ReviewRecord>(id);
        if (review is null) return NotFound();

        review.Moderation = status;
        if (!string.IsNullOrWhiteSpace(hostReply))
            review.HostReply = hostReply;

        await _session.SaveAsync(review);
        await _session.SaveChangesAsync();
        return RedirectToAction(nameof(Index), new { moderation = "Pending" });
    }
}
