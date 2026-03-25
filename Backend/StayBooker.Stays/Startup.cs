using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using OrchardCore.ContentManagement;
using OrchardCore.ContentManagement.Display.ContentDisplay;
using OrchardCore.Data.Migration;
using OrchardCore.Modules;
using OrchardCore.Mvc.Core.Utilities;
using OrchardCore.Navigation;
using OrchardCore.Security.Permissions;
using StayBooker.Stays.Controllers;
using StayBooker.Stays.Drivers;
using StayBooker.Stays.Indexes;
using StayBooker.Stays.Migrations;
using StayBooker.Stays.Models;
using StayBooker.Stays.Services;
using YesSql.Indexes;

namespace StayBooker.Stays;

public class Startup : StartupBase
{
    public override void ConfigureServices(IServiceCollection services)
    {
        // ─── Content parts + editor drivers ────────────────────────────────
        services.AddContentPart<StayPropertyPart>()
                .UseDisplayDriver<StayPropertyPartDriver>();
        services.AddContentPart<RoomTypePart>()
                .UseDisplayDriver<RoomTypePartDriver>();
        services.AddContentPart<AvailabilityWindowPart>()
                .UseDisplayDriver<AvailabilityWindowPartDriver>();

        // ─── Schema / type migrations ──────────────────────────────────────
        services.AddDataMigration<StayMigrations>();

        // ─── YesSql indexes ────────────────────────────────────────────────
        services.AddSingleton<IIndexProvider, StayPropertyIndexProvider>();
        services.AddSingleton<IIndexProvider, BookingIndexProvider>();
        services.AddSingleton<IIndexProvider, ReviewIndexProvider>();
        services.AddSingleton<IIndexProvider, FavoriteIndexProvider>();
        services.AddSingleton<IIndexProvider, ThreadIndexProvider>();

        // ─── Admin wiring ──────────────────────────────────────────────────
        services.AddScoped<INavigationProvider, AdminMenu>();
        services.AddScoped<IPermissionProvider, StayPermissions>();

        // ─── Services ──────────────────────────────────────────────────────
        services.AddScoped<PropertyMapper>();
    }

    public override void Configure(IApplicationBuilder app, IEndpointRouteBuilder routes, IServiceProvider sp)
    {
        // [ApiController] routes are picked up automatically.
        // [Admin] MVC controllers need explicit area routes.
        routes.MapAreaControllerRoute(
            name: "StayBookerBookingsAdmin",
            areaName: "StayBooker.Stays",
            pattern: "Admin/StayBooker/Bookings/{action=Index}/{id?}",
            defaults: new { controller = typeof(BookingsAdminController).ControllerName() }
        );
        routes.MapAreaControllerRoute(
            name: "StayBookerReviewsAdmin",
            areaName: "StayBooker.Stays",
            pattern: "Admin/StayBooker/Reviews/{action=Index}/{id?}",
            defaults: new { controller = typeof(ReviewsAdminController).ControllerName() }
        );
    }
}
