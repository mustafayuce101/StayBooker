import Foundation
import Observation

@Observable
final class ExploreViewModel {
    var criteria = SearchCriteria()
    var filters = SearchFilters()
    var sort: SortOption = .recommended
    var results: [Property] = []
    var isLoading = false
    var showingDestinationPicker = false
    var showingDatePicker = false
    var showingGuestPicker = false
    var showingFilters = false
    var viewMode: ViewMode = .list
    var suggestions: [String] = []

    enum ViewMode { case list, map }

    private var repo: StayRepository?

    func configure(repo: StayRepository) { self.repo = repo }

    @MainActor
    func search() async {
        guard let repo else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            results = try await repo.search(criteria: criteria, filters: filters, sort: sort)
        } catch {
            results = []
        }
    }

    @MainActor
    func loadSuggestions(query: String) async {
        suggestions = await repo?.suggestions(query: query) ?? []
    }

    func selectDestination(_ dest: String) {
        criteria.destination = dest
        showingDestinationPicker = false
    }
}
