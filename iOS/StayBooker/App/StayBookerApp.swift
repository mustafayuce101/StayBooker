import SwiftUI

@main
struct StayBookerApp: App {
    @State private var repo = MockStayRepository()
    @State private var router = DeepLinkRouter()

    var body: some Scene {
        WindowGroup {
            RootTabView(router: router)
                .environment(\.repo, repo)
                .tint(Theme.primary)
                .onOpenURL { router.handle($0) }
                .task {
                    // Screenshot automation: --deeplink staybooker://...
                    let args = ProcessInfo.processInfo.arguments
                    if let idx = args.firstIndex(of: "--deeplink"),
                       idx + 1 < args.count,
                       let url = URL(string: args[idx + 1]) {
                        try? await Task.sleep(for: .milliseconds(300))
                        router.handle(url)
                    }
                }
        }
    }
}

struct RootTabView: View {
    @Bindable var router: DeepLinkRouter
    @Environment(\.repo) private var repo
    @State private var reviewsData: [Review] = []

    var body: some View {
        TabView(selection: $router.selectedTab) {
            ExploreView(router: router)
                .tabItem { Label("Explore", systemImage: "magnifyingglass") }
                .tag(DeepLinkRouter.Tab.explore)
            SavedView()
                .tabItem { Label("Saved", systemImage: "heart") }
                .tag(DeepLinkRouter.Tab.saved)
            BookingsView()
                .tabItem { Label("Bookings", systemImage: "suitcase") }
                .tag(DeepLinkRouter.Tab.bookings)
            MessagesInboxView()
                .tabItem { Label("Messages", systemImage: "message") }
                .tag(DeepLinkRouter.Tab.messages)
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.circle") }
                .tag(DeepLinkRouter.Tab.profile)
        }
        // Global deep-link sheets (so they work regardless of current tab)
        .sheet(item: $router.presentedProperty) { prop in
            NavigationStack {
                PropertyDetailView(property: prop, criteria: SearchCriteria())
            }
        }
        .sheet(item: $router.presentedReviews) { prop in
            ReviewsView(property: prop, reviews: reviewsData)
                .task { reviewsData = await repo.reviews(propertyId: prop.id) }
        }
        .sheet(item: $router.presentedMessages) { prop in
            MessagingView(property: prop)
        }
        .sheet(isPresented: Binding(
            get: { router.presentedBooking != nil },
            set: { if !$0 { router.presentedBooking = nil } }
        )) {
            if let (p, r) = router.presentedBooking {
                BookingFlowView(property: p, room: r, criteria: SearchCriteria())
            }
        }
    }
}
