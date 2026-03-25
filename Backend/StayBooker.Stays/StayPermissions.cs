using OrchardCore.Security.Permissions;

namespace StayBooker.Stays;

public class StayPermissions : IPermissionProvider
{
    public static readonly Permission ManageAllProperties = new(
        "ManageAllProperties", "Manage all stay properties (site admin)");

    public static readonly Permission ManageOwnProperties = new(
        "ManageOwnProperties", "Manage own stay properties (property manager)",
        new[] { ManageAllProperties });

    public static readonly Permission ManageBookings = new(
        "ManageBookings", "View and update booking status");

    public static readonly Permission ModerateReviews = new(
        "ModerateReviews", "Approve/reject guest reviews and post host replies");

    public Task<IEnumerable<Permission>> GetPermissionsAsync() =>
        Task.FromResult<IEnumerable<Permission>>(new[]
        {
            ManageAllProperties, ManageOwnProperties, ManageBookings, ModerateReviews
        });

    public IEnumerable<PermissionStereotype> GetDefaultStereotypes() => new[]
    {
        new PermissionStereotype
        {
            Name = "Administrator",
            Permissions = new[] { ManageAllProperties, ManageBookings, ModerateReviews }
        },
        new PermissionStereotype
        {
            Name = "PropertyManager",
            Permissions = new[] { ManageOwnProperties, ManageBookings, ModerateReviews }
        }
    };
}
