using Microsoft.AspNetCore.Http;
using OrchardCore.ContentManagement.Display.ContentDisplay;
using OrchardCore.ContentManagement.Display.Models;
using OrchardCore.DisplayManagement.Views;
using StayBooker.Stays.Models;
using StayBooker.Stays.ViewModels;

namespace StayBooker.Stays.Drivers;

public class StayPropertyPartDriver : ContentPartDisplayDriver<StayPropertyPart>
{
    public override IDisplayResult Edit(StayPropertyPart part, BuildPartEditorContext context) =>
        Initialize<StayPropertyPartViewModel>("StayPropertyPart_Edit", vm =>
        {
            vm.PropertyType = part.PropertyType;
            vm.City = part.City;
            vm.Neighborhood = part.Neighborhood;
            vm.Address = part.Address;
            vm.Latitude = part.Latitude;
            vm.Longitude = part.Longitude;
            vm.Description = part.Description;
            vm.Rating = part.Rating;
            vm.ReviewCount = part.ReviewCount;
            vm.StarRating = part.StarRating;
            vm.HostName = part.HostName;
            vm.CheckInTime = part.CheckInTime;
            vm.CheckOutTime = part.CheckOutTime;
            vm.DistanceFromCenterKm = part.DistanceFromCenterKm;
            vm.AmenitiesCsv = string.Join(", ", part.Amenities);
        }).Location("Content:2");

    public override async Task<IDisplayResult> UpdateAsync(StayPropertyPart part, UpdatePartEditorContext context)
    {
        var vm = new StayPropertyPartViewModel();
        await context.Updater.TryUpdateModelAsync(vm, Prefix);
        part.PropertyType = vm.PropertyType;
        part.City = vm.City;
        part.Neighborhood = vm.Neighborhood;
        part.Address = vm.Address;
        part.Latitude = vm.Latitude;
        part.Longitude = vm.Longitude;
        part.Description = vm.Description;
        part.Rating = vm.Rating;
        part.ReviewCount = vm.ReviewCount;
        part.StarRating = vm.StarRating;
        part.HostName = vm.HostName;
        part.CheckInTime = vm.CheckInTime;
        part.CheckOutTime = vm.CheckOutTime;
        part.DistanceFromCenterKm = vm.DistanceFromCenterKm;
        part.Amenities = (vm.AmenitiesCsv ?? "")
            .Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .ToList();
        return Edit(part, context);
    }
}

public class RoomTypePartDriver : ContentPartDisplayDriver<RoomTypePart>
{
    public override IDisplayResult Edit(RoomTypePart part, BuildPartEditorContext context) =>
        Initialize<RoomTypePartViewModel>("RoomTypePart_Edit", vm =>
        {
            vm.MaxGuests = part.MaxGuests;
            vm.BedConfiguration = part.BedConfiguration;
            vm.SizeSqm = part.SizeSqm;
            vm.NightlyRate = part.NightlyRate;
            vm.FreeCancellation = part.FreeCancellation;
            vm.CancellationDeadlineDays = part.CancellationDeadlineDays;
            vm.BreakfastIncluded = part.BreakfastIncluded;
            vm.AvailableCount = part.AvailableCount;
            vm.RoomAmenitiesCsv = string.Join(", ", part.RoomAmenities);
        }).Location("Content:2");

    public override async Task<IDisplayResult> UpdateAsync(RoomTypePart part, UpdatePartEditorContext context)
    {
        var vm = new RoomTypePartViewModel();
        await context.Updater.TryUpdateModelAsync(vm, Prefix);
        part.MaxGuests = vm.MaxGuests;
        part.BedConfiguration = vm.BedConfiguration;
        part.SizeSqm = vm.SizeSqm;
        part.NightlyRate = vm.NightlyRate;
        part.FreeCancellation = vm.FreeCancellation;
        part.CancellationDeadlineDays = vm.CancellationDeadlineDays;
        part.BreakfastIncluded = vm.BreakfastIncluded;
        part.AvailableCount = vm.AvailableCount;
        part.RoomAmenities = (vm.RoomAmenitiesCsv ?? "")
            .Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .ToList();
        return Edit(part, context);
    }
}

public class AvailabilityWindowPartDriver : ContentPartDisplayDriver<AvailabilityWindowPart>
{
    public override IDisplayResult Edit(AvailabilityWindowPart part, BuildPartEditorContext context) =>
        Initialize<AvailabilityWindowPartViewModel>("AvailabilityWindowPart_Edit", vm =>
        {
            vm.From = part.From == default ? DateTime.Today : part.From;
            vm.To = part.To == default ? DateTime.Today.AddDays(7) : part.To;
            vm.OverrideNightlyRate = part.OverrideNightlyRate;
            vm.AvailableCount = part.AvailableCount;
            vm.Closed = part.Closed;
        }).Location("Content:1");

    public override async Task<IDisplayResult> UpdateAsync(AvailabilityWindowPart part, UpdatePartEditorContext context)
    {
        var vm = new AvailabilityWindowPartViewModel();
        await context.Updater.TryUpdateModelAsync(vm, Prefix);
        part.From = vm.From;
        part.To = vm.To;
        part.OverrideNightlyRate = vm.OverrideNightlyRate;
        part.AvailableCount = vm.AvailableCount;
        part.Closed = vm.Closed;
        return Edit(part, context);
    }
}
