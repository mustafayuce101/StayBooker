import SwiftUI

/// The hero search card at the top of Explore. Four tappable rows.
struct SearchBarView: View {
    @Bindable var vm: ExploreViewModel

    var body: some View {
        VStack(spacing: 1) {
            row(icon: "magnifyingglass",
                title: vm.criteria.destination.isEmpty ? "Where to?" : vm.criteria.destination,
                subtitle: vm.criteria.destination.isEmpty ? "Search destinations" : nil,
                isPlaceholder: vm.criteria.destination.isEmpty) {
                vm.showingDestinationPicker = true
            }
            Divider().padding(.horizontal, 12)
            row(icon: "calendar",
                title: vm.criteria.dateSummary,
                subtitle: "\(vm.criteria.nights) night\(vm.criteria.nights == 1 ? "" : "s")") {
                vm.showingDatePicker = true
            }
            Divider().padding(.horizontal, 12)
            row(icon: "person.2",
                title: vm.criteria.guestSummary,
                subtitle: nil) {
                vm.showingGuestPicker = true
            }
            Button {
                Task { await vm.search() }
            } label: {
                Label("Search", systemImage: "magnifyingglass")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(12)
        }
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .stroke(Theme.accent, lineWidth: 3)
        )
        .shadow(color: Theme.cardShadow, radius: 8, y: 4)
    }

    private func row(icon: String, title: String, subtitle: String?, isPlaceholder: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(Theme.primary)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(isPlaceholder ? .regular : .semibold))
                        .foregroundStyle(isPlaceholder ? .secondary : .primary)
                    if let subtitle {
                        Text(subtitle).font(.caption).foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Destination picker sheet

struct DestinationPickerSheet: View {
    @Bindable var vm: ExploreViewModel
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if query.isEmpty {
                    Section("Popular destinations") {
                        ForEach(SampleData.destinations, id: \.self) { dest in
                            destinationRow(dest)
                        }
                    }
                } else {
                    ForEach(vm.suggestions, id: \.self) { dest in
                        destinationRow(dest)
                    }
                }
            }
            .searchable(text: $query, prompt: "City, region, or neighbourhood")
            .onChange(of: query) { _, new in
                Task { await vm.loadSuggestions(query: new) }
            }
            .navigationTitle("Where to?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func destinationRow(_ dest: String) -> some View {
        Button {
            vm.selectDestination(dest)
            Task { await vm.search() }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "mappin.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Theme.primary)
                Text(dest)
                Spacer()
            }
        }
        .foregroundStyle(.primary)
    }
}

// MARK: - Date picker sheet

struct DatePickerSheet: View {
    @Binding var criteria: SearchCriteria
    @Environment(\.dismiss) private var dismiss
    @State private var localCheckIn: Date = .now
    @State private var localCheckOut: Date = .now

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HStack(spacing: 0) {
                        dateBox("Check-in", date: localCheckIn)
                        Image(systemName: "arrow.right")
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                        dateBox("Check-out", date: localCheckOut)
                    }
                    .padding(.horizontal)

                    DatePicker("Check-in", selection: $localCheckIn,
                               in: Date()..., displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .onChange(of: localCheckIn) { _, new in
                            if localCheckOut <= new {
                                localCheckOut = Calendar.current.date(byAdding: .day, value: 1, to: new)!
                            }
                        }
                        .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Check-out").font(.headline).padding(.horizontal)
                        DatePicker("Check-out", selection: $localCheckOut,
                                   in: Calendar.current.date(byAdding: .day, value: 1, to: localCheckIn)!...,
                                   displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Select dates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        criteria.checkIn = localCheckIn
                        criteria.checkOut = localCheckOut
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            localCheckIn = criteria.checkIn
            localCheckOut = criteria.checkOut
        }
    }

    private func dateBox(_ label: String, date: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(date.shortFormatted).font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Guest picker sheet

struct GuestPickerSheet: View {
    @Binding var criteria: SearchCriteria
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                stepperRow("Adults", subtitle: "Ages 18+", value: $criteria.adults, range: 1...16)
                stepperRow("Children", subtitle: "Ages 0–17", value: $criteria.children, range: 0...8)
                stepperRow("Rooms", subtitle: nil, value: $criteria.rooms, range: 1...8)
            }
            .navigationTitle("Guests & rooms")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .presentationDetents([.height(280)])
    }

    private func stepperRow(_ title: String, subtitle: String?, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body)
                if let subtitle { Text(subtitle).font(.caption).foregroundStyle(.secondary) }
            }
            Spacer()
            HStack(spacing: 16) {
                Button { if value.wrappedValue > range.lowerBound { value.wrappedValue -= 1 } } label: {
                    Image(systemName: "minus.circle")
                        .font(.title2)
                        .foregroundStyle(value.wrappedValue > range.lowerBound ? Theme.primary : .gray.opacity(0.4))
                }
                .buttonStyle(.plain)
                Text("\(value.wrappedValue)").font(.headline).frame(minWidth: 24)
                Button { if value.wrappedValue < range.upperBound { value.wrappedValue += 1 } } label: {
                    Image(systemName: "plus.circle")
                        .font(.title2)
                        .foregroundStyle(value.wrappedValue < range.upperBound ? Theme.primary : .gray.opacity(0.4))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}
