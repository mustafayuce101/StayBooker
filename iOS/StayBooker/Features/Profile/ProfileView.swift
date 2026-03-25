import SwiftUI

struct ProfileView: View {
    @Environment(\.repo) private var repo
    @State private var profile: UserProfile?
    @State private var bookingCount = 0
    @State private var savedCount = 0

    var body: some View {
        NavigationStack {
            List {
                if let profile {
                    Section {
                        HStack(spacing: 16) {
                            RemoteImage(url: profile.avatarURL)
                                .frame(width: 72, height: 72)
                                .clipShape(Circle())
                            VStack(alignment: .leading, spacing: 4) {
                                Text(profile.displayName).font(.headline)
                                Text(profile.email).font(.caption).foregroundStyle(.secondary)
                                Text("Member since \(profile.memberSince.formatted(.dateTime.year()))")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    Section {
                        HStack(spacing: 0) {
                            statBox(value: bookingCount, label: "Bookings")
                            Divider()
                            statBox(value: savedCount, label: "Saved")
                        }
                        .frame(height: 60)
                    }
                    Section("Account") {
                        Label("Personal details", systemImage: "person")
                        Label("Payment methods", systemImage: "creditcard")
                        Label("Notifications", systemImage: "bell")
                        Label("Privacy & sharing", systemImage: "lock")
                    }
                    Section("Support") {
                        Label("Help centre", systemImage: "questionmark.circle")
                        Label("Contact us", systemImage: "envelope")
                        Label("Terms of service", systemImage: "doc.text")
                    }
                    Section {
                        Button("Sign out", role: .destructive) {}
                    }
                }
            }
            .navigationTitle("Profile")
            .task {
                profile = await repo.profile()
                bookingCount = await repo.bookings().count
                savedCount = await repo.favorites().count
            }
        }
    }

    private func statBox(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)").font(.title2.bold())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
