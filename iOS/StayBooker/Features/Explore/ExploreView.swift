import SwiftUI

struct ExploreView: View {
    var router: DeepLinkRouter? = nil
    @Environment(\.repo) private var repo
    @State private var vm = ExploreViewModel()
    @State private var favorites: Set<String> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    SearchBarView(vm: vm)
                        .padding(.horizontal)
                        .padding(.top, 8)

                    // Toolbar: sort + filter + view toggle
                    if !vm.results.isEmpty {
                        resultsToolbar
                    }

                    // Results
                    if vm.isLoading {
                        ProgressView("Finding stays…")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 60)
                    } else if vm.results.isEmpty {
                        emptyState
                    } else if vm.viewMode == .list {
                        listContent
                    } else {
                        MapResultsView(properties: vm.results, nights: vm.criteria.nights, favorites: favorites) {
                            toggleFavorite($0)
                        }
                        .frame(height: 520)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 24)
            }
            .background(Theme.background)
            .navigationTitle("StayBooker")
            .navigationDestination(for: Property.self) { prop in
                PropertyDetailView(property: prop, criteria: vm.criteria)
            }
            .sheet(isPresented: $vm.showingDestinationPicker) {
                DestinationPickerSheet(vm: vm)
            }
            .sheet(isPresented: $vm.showingDatePicker) {
                DatePickerSheet(criteria: $vm.criteria)
                    .onDisappear { Task { await vm.search() } }
            }
            .sheet(isPresented: $vm.showingGuestPicker) {
                GuestPickerSheet(criteria: $vm.criteria)
                    .onDisappear { Task { await vm.search() } }
            }
            .sheet(isPresented: $vm.showingFilters) {
                FilterSheet(filters: $vm.filters, sort: $vm.sort) {
                    Task { await vm.search() }
                }
            }
            .task {
                vm.configure(repo: repo)
                favorites = await repo.favorites()
                await vm.search()
            }
            .onChange(of: router?.forceFilters ?? false) { _, show in
                if show { vm.showingFilters = true; router?.forceFilters = false }
            }
            .onChange(of: router?.forceMap ?? false) { _, show in
                if show { vm.viewMode = .map; router?.forceMap = false }
            }
            .onChange(of: router?.forceSearch) { _, city in
                if let city { vm.selectDestination(city); router?.forceSearch = nil; Task { await vm.search() } }
            }
        }
    }

    // MARK: - Subviews

    private var resultsToolbar: some View {
        HStack(spacing: 10) {
            Button { vm.showingFilters = true } label: {
                HStack(spacing: 6) {
                    Image(systemName: "slider.horizontal.3")
                    Text("Filters")
                    if vm.filters.activeCount > 0 {
                        Text("\(vm.filters.activeCount)")
                            .font(.caption2.bold())
                            .foregroundStyle(.white)
                            .padding(5)
                            .background(Theme.primary, in: Circle())
                    }
                }
            }
            .buttonStyle(SecondaryButtonStyle())

            Menu {
                ForEach(SortOption.allCases) { opt in
                    Button {
                        vm.sort = opt
                        Task { await vm.search() }
                    } label: {
                        Label(opt.label, systemImage: vm.sort == opt ? "checkmark" : "")
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.arrow.down")
                    Text("Sort")
                }
            }
            .buttonStyle(SecondaryButtonStyle())

            Spacer()

            Picker("View", selection: $vm.viewMode) {
                Image(systemName: "list.bullet").tag(ExploreViewModel.ViewMode.list)
                Image(systemName: "map").tag(ExploreViewModel.ViewMode.map)
            }
            .pickerStyle(.segmented)
            .frame(width: 100)
        }
        .padding(.horizontal)
    }

    private var listContent: some View {
        LazyVStack(spacing: 16) {
            Text("\(vm.results.count) propert\(vm.results.count == 1 ? "y" : "ies") found")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)

            ForEach(vm.results) { prop in
                NavigationLink(value: prop) {
                    PropertyCard(
                        property: prop,
                        nights: vm.criteria.nights,
                        isFavorite: favorites.contains(prop.id),
                        onFavorite: { toggleFavorite(prop.id) }
                    )
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bed.double")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Start your search")
                .font(.headline)
            Text("Pick a destination, dates and guests to find your perfect stay.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            // Quick picks
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(SampleData.destinations.prefix(6), id: \.self) { dest in
                        Button {
                            vm.selectDestination(dest)
                            Task { await vm.search() }
                        } label: {
                            VStack(spacing: 8) {
                                RemoteImage(url: SampleData.img("city-\(dest)", 300, 200))
                                    .frame(width: 140, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                Text(dest).font(.caption.weight(.semibold))
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 40)
    }

    private func toggleFavorite(_ id: String) {
        Task {
            await repo.toggleFavorite(propertyId: id)
            favorites = await repo.favorites()
        }
    }
}
