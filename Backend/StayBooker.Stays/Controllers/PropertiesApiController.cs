using Microsoft.AspNetCore.Mvc;
using OrchardCore.ContentManagement;
using StayBooker.Stays.Indexes;
using StayBooker.Stays.Models;
using StayBooker.Stays.Services;
using YesSql;
using YesSql.Services;

namespace StayBooker.Stays.Controllers;

[ApiController]
[Route("api/properties")]
[IgnoreAntiforgeryToken]
public class PropertiesApiController : ControllerBase
{
    private readonly ISession _session;
    private readonly IContentManager _content;
    private readonly PropertyMapper _mapper;

    public PropertiesApiController(ISession session, IContentManager content, PropertyMapper mapper)
    {
        _session = session;
        _content = content;
        _mapper = mapper;
    }

    /// <summary>
    /// GET /api/properties/search?destination=Lisbon&minRating=8&sort=priceLowToHigh
    /// Uses SQL index for city/type/rating/price filters → fast even at scale.
    /// Amenity filtering happens in-memory (amenities are array-valued, no index).
    /// </summary>
    [HttpGet("search")]
    public async Task<ActionResult<List<PropertyDto>>> Search([FromQuery] SearchRequest req)
    {
        var query = _session.Query<ContentItem, StayPropertyIndex>()
            .Where(x => x.Published);

        if (!string.IsNullOrWhiteSpace(req.Destination))
        {
            var dest = req.Destination.Trim();
            query = query.Where(x => x.City.Contains(dest) || x.Neighborhood.Contains(dest));
        }
        if (req.Types is { Count: > 0 })
        {
            query = query.Where(x => x.PropertyType.IsIn(req.Types));
        }
        if (req.MinRating > 0)
        {
            query = query.Where(x => x.Rating >= req.MinRating);
        }
        if (req.MinPrice > 0 || req.MaxPrice < 100000)
        {
            query = query.Where(x => x.LowestNightlyRate >= req.MinPrice && x.LowestNightlyRate <= req.MaxPrice);
        }

        // Sort
        query = req.Sort switch
        {
            "priceLowToHigh"    => query.OrderBy(x => x.LowestNightlyRate),
            "priceHighToLow"    => query.OrderByDescending(x => x.LowestNightlyRate),
            "ratingHighToLow"   => query.OrderByDescending(x => x.Rating),
            "distanceFromCenter"=> query.OrderBy(x => x.DistanceFromCenterKm),
            _                   => query.OrderByDescending(x => x.Rating).ThenByDescending(x => x.ReviewCount)
        };

        var items = await query.Take(100).ListAsync();

        // Post-filter: amenities & guest capacity (require loading full doc)
        var guests = req.Adults + req.Children;
        var results = items
            .Select(_mapper.Map)
            .Where(p => p is not null)
            .Select(p => p!)
            .Where(p => req.Amenities is null || req.Amenities.All(a => p.Amenities.Contains(a)))
            .Where(p => p.RoomTypes.Any(r => r.MaxGuests * req.Rooms >= guests))
            .ToList();

        return Ok(results);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<PropertyDto>> Get(string id)
    {
        var item = await _content.GetAsync(id, VersionOptions.Published);
        var dto = _mapper.Map(item);
        return dto is null ? NotFound() : Ok(dto);
    }

    [HttpGet("suggestions")]
    public async Task<ActionResult<List<string>>> Suggestions([FromQuery] string? q)
    {
        var query = _session.QueryIndex<StayPropertyIndex>().Where(x => x.Published);
        if (!string.IsNullOrWhiteSpace(q))
            query = query.Where(x => x.City.Contains(q) || x.Neighborhood.Contains(q));

        var rows = await query.Take(50).ListAsync();
        var cities = rows.Select(r => r.City).Distinct();
        var hoods = rows.Select(r => r.Neighborhood).Distinct();
        return Ok(cities.Concat(hoods).Distinct().Take(8).ToList());
    }
}
