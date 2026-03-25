using OrchardCore.Modules.Manifest;

[assembly: Module(
    Name = "StayBooker Stays",
    Author = "StayBooker",
    Website = "https://staybooker.local",
    Version = "1.0.0",
    Description = "Hotel & stay booking: properties, rooms, bookings, reviews, messaging. CMS-managed.",
    Category = "Travel",
    Dependencies = new[] {
        "OrchardCore.Contents",
        "OrchardCore.ContentFields",
        "OrchardCore.Title",
        "OrchardCore.Media",
        "OrchardCore.Taxonomies",
        "OrchardCore.Flows",
        "OrchardCore.Admin",
        "OrchardCore.Roles"
    }
)]
