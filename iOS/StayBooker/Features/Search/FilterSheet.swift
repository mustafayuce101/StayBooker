import SwiftUI

struct FilterSheet: View {
    @Binding var filters: SearchFilters
    @Binding var sort: SortOption
    var onApply: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var local = SearchFilters()

    var body: some View {
        NavigationStack {
            Form {
                Section("Sort by") {
                    ForEach(SortOption.allCases) { opt in
                        Button {
                            sort = opt
                        } label: {
                            HStack {
                                Text(opt.label).foregroundStyle(.primary)
                                Spacer()
                                if sort == opt { Image(systemName: "checkmark").foregroundStyle(Theme.primary) }
                            }
                        }
                    }
                }

                Section("Price per night") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("€\(Int(local.priceRange.lowerBound)) – €\(Int(local.priceRange.upperBound))\(local.priceRange.upperBound >= 1000 ? "+" : "")")
                            .font(.subheadline.weight(.semibold))
                        RangeSlider(range: $local.priceRange, bounds: 0...1000)
                            .frame(height: 30)
                    }
                    .padding(.vertical, 4)
                }

                Section("Minimum rating") {
                    Picker("Minimum rating", selection: $local.minRating) {
                        Text("Any").tag(0.0)
                        Text("7+ Good").tag(7.0)
                        Text("8+ Very good").tag(8.0)
                        Text("9+ Exceptional").tag(9.0)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Property type") {
                    ForEach(PropertyType.allCases) { type in
                        Toggle(isOn: binding(for: type)) {
                            Label(type.label, systemImage: type.icon)
                        }
                    }
                }

                Section("Amenities") {
                    ForEach([Amenity.freeCancellation, .breakfast, .wifi, .pool, .parking, .airConditioning, .petFriendly, .familyRooms, .spa, .gym, .kitchen, .airportShuttle]) { amenity in
                        Toggle(isOn: binding(for: amenity)) {
                            Label(amenity.label, systemImage: amenity.icon)
                        }
                    }
                }
            }
            .navigationTitle("Filter & Sort")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") { local = SearchFilters() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        filters = local
                        onApply()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear { local = filters }
    }

    private func binding(for type: PropertyType) -> Binding<Bool> {
        Binding(
            get: { local.types.contains(type) },
            set: { if $0 { local.types.insert(type) } else { local.types.remove(type) } }
        )
    }
    private func binding(for amenity: Amenity) -> Binding<Bool> {
        Binding(
            get: { local.amenities.contains(amenity) },
            set: { if $0 { local.amenities.insert(amenity) } else { local.amenities.remove(amenity) } }
        )
    }
}

/// Simple two-thumb range slider.
struct RangeSlider: View {
    @Binding var range: ClosedRange<Double>
    let bounds: ClosedRange<Double>

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let lowX = position(for: range.lowerBound, width: width)
            let highX = position(for: range.upperBound, width: width)

            ZStack(alignment: .leading) {
                Capsule().fill(Color.gray.opacity(0.25)).frame(height: 4)
                Capsule().fill(Theme.primary).frame(width: highX - lowX, height: 4).offset(x: lowX)
                thumb.offset(x: lowX - 12)
                    .gesture(drag(isLow: true, width: width))
                thumb.offset(x: highX - 12)
                    .gesture(drag(isLow: false, width: width))
            }
        }
    }

    private var thumb: some View {
        Circle().fill(.white).frame(width: 24, height: 24)
            .shadow(color: .black.opacity(0.2), radius: 3, y: 1)
            .overlay(Circle().stroke(Theme.primary, lineWidth: 2))
    }

    private func position(for value: Double, width: CGFloat) -> CGFloat {
        let pct = (value - bounds.lowerBound) / (bounds.upperBound - bounds.lowerBound)
        return CGFloat(pct) * width
    }

    private func drag(isLow: Bool, width: CGFloat) -> some Gesture {
        DragGesture().onChanged { g in
            let pct = max(0, min(1, g.location.x / width))
            let val = bounds.lowerBound + Double(pct) * (bounds.upperBound - bounds.lowerBound)
            let stepped = (val / 10).rounded() * 10
            if isLow {
                range = min(stepped, range.upperBound - 10)...range.upperBound
            } else {
                range = range.lowerBound...max(stepped, range.lowerBound + 10)
            }
        }
    }
}
