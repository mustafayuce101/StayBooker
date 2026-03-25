import SwiftUI

struct MessagingView: View {
    let property: Property

    @Environment(\.repo) private var repo
    @Environment(\.dismiss) private var dismiss
    @State private var thread: MessageThread?
    @State private var draft = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            if let thread {
                                ForEach(thread.messages) { msg in
                                    MessageBubble(message: msg)
                                        .id(msg.id)
                                }
                            } else {
                                VStack(spacing: 12) {
                                    Image(systemName: "message.circle").font(.system(size: 48)).foregroundStyle(.secondary)
                                    Text("Start a conversation with \(property.hostName)").font(.subheadline).foregroundStyle(.secondary)
                                }
                                .padding(.top, 80)
                            }
                        }
                        .padding(16)
                    }
                    .onChange(of: thread?.messages.count) { _, _ in
                        if let last = thread?.messages.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }
                composer
            }
            .background(Theme.background)
            .navigationTitle(property.hostName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 10) {
                        RemoteImage(url: property.imageURLs.first)
                            .frame(width: 32, height: 32).clipShape(Circle())
                        VStack(spacing: 0) {
                            Text(property.hostName).font(.subheadline.weight(.semibold))
                            Text(property.name).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                }
            }
            .task { thread = await repo.thread(propertyId: property.id) }
        }
    }

    private var composer: some View {
        HStack(spacing: 12) {
            TextField("Write a message…", text: $draft, axis: .vertical)
                .lineLimit(1...4)
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(Theme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 20))
            Button(action: send) {
                Image(systemName: "arrow.up.circle.fill").font(.system(size: 32)).foregroundStyle(Theme.primary)
            }
            .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(12)
        .background(.regularMaterial)
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        draft = ""
        Task {
            _ = try? await repo.sendMessage(propertyId: property.id, body: text)
            thread = await repo.thread(propertyId: property.id)
            // Poll once for auto-reply
            try? await Task.sleep(for: .seconds(2.5))
            thread = await repo.thread(propertyId: property.id)
        }
    }
}

struct MessageBubble: View {
    let message: Message

    var body: some View {
        HStack {
            if message.fromGuest { Spacer(minLength: 60) }
            VStack(alignment: message.fromGuest ? .trailing : .leading, spacing: 4) {
                Text(message.body)
                    .font(.subheadline)
                    .foregroundStyle(message.fromGuest ? .white : .primary)
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(message.fromGuest ? Theme.primary : Theme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                Text(message.sentAt.formatted(.dateTime.hour().minute()))
                    .font(.caption2).foregroundStyle(.secondary)
            }
            if !message.fromGuest { Spacer(minLength: 60) }
        }
    }
}

/// Inbox view — list of all threads
struct MessagesInboxView: View {
    @Environment(\.repo) private var repo
    @State private var threads: [MessageThread] = []
    @State private var selectedProperty: Property?

    var body: some View {
        NavigationStack {
            Group {
                if threads.isEmpty {
                    ContentUnavailableView("No messages", systemImage: "message",
                        description: Text("Start a conversation from any property page."))
                } else {
                    List(threads) { thread in
                        Button {
                            selectedProperty = SampleData.properties.first { $0.id == thread.propertyId }
                        } label: {
                            threadRow(thread)
                        }
                        .foregroundStyle(.primary)
                    }
                }
            }
            .navigationTitle("Messages")
            .task { threads = await repo.threads() }
            .refreshable { threads = await repo.threads() }
            .sheet(item: $selectedProperty) { MessagingView(property: $0) }
        }
    }

    private func threadRow(_ thread: MessageThread) -> some View {
        HStack(spacing: 12) {
            RemoteImage(url: thread.propertyImageURL).frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(thread.hostName).font(.subheadline.weight(.semibold))
                    Spacer()
                    Text(thread.lastMessageAt.formatted(.relative(presentation: .named))).font(.caption2).foregroundStyle(.secondary)
                }
                Text(thread.propertyName).font(.caption).foregroundStyle(.secondary)
                if let last = thread.messages.last {
                    Text(last.body).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            if thread.unreadCount > 0 {
                Text("\(thread.unreadCount)").font(.caption2.bold()).foregroundStyle(.white)
                    .padding(6).background(Theme.primary, in: Circle())
            }
        }
        .padding(.vertical, 4)
    }
}
