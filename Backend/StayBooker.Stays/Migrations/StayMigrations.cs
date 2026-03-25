using OrchardCore.ContentManagement.Metadata;
using OrchardCore.ContentManagement.Metadata.Settings;
using OrchardCore.Data.Migration;
using OrchardCore.Flows.Models;
using StayBooker.Stays.Indexes;
using StayBooker.Stays.Models;
using YesSql.Sql;

namespace StayBooker.Stays.Migrations;

public class StayMigrations : DataMigration
{
    private readonly IContentDefinitionManager _cdm;

    public StayMigrations(IContentDefinitionManager cdm) => _cdm = cdm;

    public async Task<int> CreateAsync()
    {
        // ─── ContentParts ──────────────────────────────────────────────────
        await _cdm.AlterPartDefinitionAsync(nameof(StayPropertyPart), p => p
            .WithDescription("Core property data: type, location, rating, host, policies.")
            .Attachable());

        await _cdm.AlterPartDefinitionAsync(nameof(RoomTypePart), p => p
            .WithDescription("Room configuration, pricing, cancellation policy.")
            .Attachable());

        await _cdm.AlterPartDefinitionAsync(nameof(AvailabilityWindowPart), p => p
            .WithDescription("Date-range availability & price override.")
            .Attachable());

        // ─── AvailabilityWindow content type (nested inside RoomType bag) ──
        await _cdm.AlterTypeDefinitionAsync("AvailabilityWindow", t => t
            .WithPart(nameof(AvailabilityWindowPart))
            .Stereotype("Widget"));

        // ─── RoomType content type ─────────────────────────────────────────
        await _cdm.AlterTypeDefinitionAsync("RoomType", t => t
            .DisplayedAs("Room Type")
            .WithPart("TitlePart", p => p.WithPosition("0"))
            .WithPart(nameof(RoomTypePart), p => p.WithPosition("1"))
            .WithPart("RoomPhotos", "BagPart", p => p
                .WithDisplayName("Photos")
                .WithDescription("Room-specific photos.")
                .WithPosition("2")
                .WithSettings(new BagPartSettings { ContainedContentTypes = new[] { "Image" } }))
            .WithPart("Availability", "BagPart", p => p
                .WithDisplayName("Availability Calendar")
                .WithDescription("Seasonal pricing & blackout dates. Each window overrides the base rate.")
                .WithPosition("3")
                .WithSettings(new BagPartSettings { ContainedContentTypes = new[] { "AvailabilityWindow" } }))
            .Stereotype("Widget")); // Widget stereotype → usable inside BagPart

        // ─── StayProperty content type ─────────────────────────────────────
        await _cdm.AlterTypeDefinitionAsync("StayProperty", t => t
            .DisplayedAs("Stay Property")
            .Creatable()
            .Listable()
            .Draftable()
            .Versionable()
            .Securable()   // enables per-item permissions → PropertyManager can own specific properties
            .WithPart("TitlePart", p => p.WithPosition("0"))
            .WithPart(nameof(StayPropertyPart), p => p.WithPosition("1"))
            // TODO(M2): Gallery must be a MediaField attached to StayPropertyPart via
            // .WithField("Gallery", f => f.OfType("MediaField")), not a part on the type.
            // Stubbed out here to keep M1 compiling — fix in M2 before creating real properties.
            .WithPart("RoomTypes", "BagPart", p => p
                .WithDisplayName("Room Types")
                .WithDescription("All bookable room configurations for this property.")
                .WithPosition("3")
                .WithSettings(new BagPartSettings { ContainedContentTypes = new[] { "RoomType" } }))
        );

        // ─── PromoBanner (CMS-managed marketing content) ───────────────────
        await _cdm.AlterTypeDefinitionAsync("PromoBanner", t => t
            .DisplayedAs("Promo Banner")
            .Creatable().Listable().Draftable()
            .WithPart("TitlePart")
            .WithPart("MarkdownBodyPart"));
            // TODO(M2): attach banner image as MediaField on a part, not as a part itself.

        // ─── HelpPage (support content) ────────────────────────────────────
        await _cdm.AlterTypeDefinitionAsync("HelpPage", t => t
            .DisplayedAs("Help Page")
            .Creatable().Listable().Draftable().Versionable()
            .WithPart("TitlePart")
            .WithPart("MarkdownBodyPart")
            .WithPart("AutoroutePart"));

        // ─── SQL index tables ──────────────────────────────────────────────
        await SchemaBuilder.CreateMapIndexTableAsync<StayPropertyIndex>(table => table
            .Column<string>(nameof(StayPropertyIndex.ContentItemId), c => c.WithLength(26))
            .Column<string>(nameof(StayPropertyIndex.PropertyType), c => c.WithLength(32))
            .Column<string>(nameof(StayPropertyIndex.City), c => c.WithLength(128))
            .Column<string>(nameof(StayPropertyIndex.Neighborhood), c => c.WithLength(128))
            .Column<double>(nameof(StayPropertyIndex.Rating))
            .Column<int>(nameof(StayPropertyIndex.ReviewCount))
            .Column<decimal>(nameof(StayPropertyIndex.LowestNightlyRate))
            .Column<double>(nameof(StayPropertyIndex.DistanceFromCenterKm))
            .Column<bool>(nameof(StayPropertyIndex.Published))
        );
        await SchemaBuilder.AlterIndexTableAsync<StayPropertyIndex>(t => t
            .CreateIndex("IDX_StayProperty_City", nameof(StayPropertyIndex.City), nameof(StayPropertyIndex.Published)));
        await SchemaBuilder.AlterIndexTableAsync<StayPropertyIndex>(t => t
            .CreateIndex("IDX_StayProperty_Rating", nameof(StayPropertyIndex.Rating)));

        await SchemaBuilder.CreateMapIndexTableAsync<BookingIndex>(table => table
            .Column<long>(nameof(BookingIndex.BookingId))
            .Column<string>(nameof(BookingIndex.Reference), c => c.WithLength(16))
            .Column<string>(nameof(BookingIndex.UserId), c => c.WithLength(64))
            .Column<string>(nameof(BookingIndex.PropertyContentItemId), c => c.WithLength(26))
            .Column<DateTime>(nameof(BookingIndex.CheckIn))
            .Column<DateTime>(nameof(BookingIndex.CheckOut))
            .Column<int>(nameof(BookingIndex.Status))
            .Column<DateTime>(nameof(BookingIndex.CreatedAt))
        );
        await SchemaBuilder.AlterIndexTableAsync<BookingIndex>(t => t
            .CreateIndex("IDX_Booking_User", nameof(BookingIndex.UserId), nameof(BookingIndex.Status)));
        await SchemaBuilder.AlterIndexTableAsync<BookingIndex>(t => t
            .CreateIndex("IDX_Booking_Property_Dates", nameof(BookingIndex.PropertyContentItemId), nameof(BookingIndex.CheckIn), nameof(BookingIndex.CheckOut)));

        await SchemaBuilder.CreateMapIndexTableAsync<ReviewIndex>(table => table
            .Column<long>(nameof(ReviewIndex.ReviewId))
            .Column<string>(nameof(ReviewIndex.PropertyContentItemId), c => c.WithLength(26))
            .Column<long>(nameof(ReviewIndex.BookingId))
            .Column<string>(nameof(ReviewIndex.UserId), c => c.WithLength(64))
            .Column<double>(nameof(ReviewIndex.Rating))
            .Column<int>(nameof(ReviewIndex.Moderation))
            .Column<DateTime>(nameof(ReviewIndex.CreatedAt))
        );
        await SchemaBuilder.AlterIndexTableAsync<ReviewIndex>(t => t
            .CreateIndex("IDX_Review_Property", nameof(ReviewIndex.PropertyContentItemId), nameof(ReviewIndex.Moderation)));

        await SchemaBuilder.CreateMapIndexTableAsync<FavoriteIndex>(table => table
            .Column<string>(nameof(FavoriteIndex.UserId), c => c.WithLength(64))
            .Column<string>(nameof(FavoriteIndex.PropertyContentItemId), c => c.WithLength(26))
        );
        await SchemaBuilder.AlterIndexTableAsync<FavoriteIndex>(t => t
            .CreateIndex("IDX_Favorite_User", nameof(FavoriteIndex.UserId)));

        await SchemaBuilder.CreateMapIndexTableAsync<ThreadIndex>(table => table
            .Column<string>(nameof(ThreadIndex.UserId), c => c.WithLength(64))
            .Column<string>(nameof(ThreadIndex.PropertyContentItemId), c => c.WithLength(26))
            .Column<DateTime>(nameof(ThreadIndex.LastMessageAt))
        );

        return 1;
    }
}
