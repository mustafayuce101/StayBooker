import SwiftUI
import Observation

/// Dev helper: lets `xcrun simctl openurl` drive the app for screenshot automation.
/// staybooker://tab/saved
/// staybooker://property/p1
/// staybooker://search?city=Lisbon
/// staybooker://filters
/// staybooker://map
/// staybooker://booking/p1/p1r2
/// staybooker://reviews/p1
/// staybooker://messages/p1
@Observable
final class DeepLinkRouter {
    var selectedTab: Tab = .explore
    var presentedProperty: Property?
    var presentedReviews: Property?
    var presentedMessages: Property?
    var presentedBooking: (Property, RoomType)?
    var forceFilters = false
    var forceMap = false
    var forceSearch: String?

    enum Tab: Hashable { case explore, saved, bookings, messages, profile }

    func handle(_ url: URL) {
        guard url.scheme == "staybooker" else { return }
        let host = url.host() ?? ""
        let path = url.pathComponents.filter { $0 != "/" }

        switch host {
        case "tab":
            switch path.first {
            case "saved": selectedTab = .saved
            case "bookings": selectedTab = .bookings
            case "messages": selectedTab = .messages
            case "profile": selectedTab = .profile
            default: selectedTab = .explore
            }
        case "property":
            if let id = path.first, let p = SampleData.properties.first(where: { $0.id == id }) {
                presentedProperty = p
            }
        case "search":
            forceSearch = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                .queryItems?.first(where: { $0.name == "city" })?.value
            selectedTab = .explore
        case "filters":
            forceFilters = true; selectedTab = .explore
        case "map":
            forceMap = true; selectedTab = .explore
        case "booking":
            if path.count >= 2,
               let p = SampleData.properties.first(where: { $0.id == path[0] }),
               let r = p.roomTypes.first(where: { $0.id == path[1] }) {
                presentedBooking = (p, r)
            }
        case "reviews":
            if let id = path.first, let p = SampleData.properties.first(where: { $0.id == id }) {
                presentedReviews = p
            }
        case "messages":
            if let id = path.first, let p = SampleData.properties.first(where: { $0.id == id }) {
                presentedMessages = p
            }
        default: break
        }
    }
}
