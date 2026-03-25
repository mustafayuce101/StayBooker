using Microsoft.Extensions.Localization;
using OrchardCore.Navigation;

namespace StayBooker.Stays;

public class AdminMenu : INavigationProvider
{
    private readonly IStringLocalizer S;
    public AdminMenu(IStringLocalizer<AdminMenu> localizer) => S = localizer;

    public ValueTask BuildNavigationAsync(string name, NavigationBuilder builder)
    {
        if (!string.Equals(name, "admin", StringComparison.OrdinalIgnoreCase))
            return ValueTask.CompletedTask;

        builder.Add(S["StayBooker"], "1.5", root => root
            .AddClass("staybooker").Id("staybooker")
            .Add(S["Properties"], "1", item => item
                .Action("List", "Admin", new { area = "OrchardCore.Contents", contentTypeId = "StayProperty" })
                .Permission(StayPermissions.ManageOwnProperties)
                .LocalNav())
            .Add(S["Bookings"], "2", item => item
                .Action("Index", "BookingsAdmin", new { area = "StayBooker.Stays" })
                .Permission(StayPermissions.ManageBookings)
                .LocalNav())
            .Add(S["Review Moderation"], "3", item => item
                .Action("Index", "ReviewsAdmin", new { area = "StayBooker.Stays" })
                .Permission(StayPermissions.ModerateReviews)
                .LocalNav())
            .Add(S["Promo Banners"], "4", item => item
                .Action("List", "Admin", new { area = "OrchardCore.Contents", contentTypeId = "PromoBanner" })
                .LocalNav())
            .Add(S["Help Pages"], "5", item => item
                .Action("List", "Admin", new { area = "OrchardCore.Contents", contentTypeId = "HelpPage" })
                .LocalNav())
        );

        return ValueTask.CompletedTask;
    }
}
