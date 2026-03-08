import SwiftUI

struct WebhookDetailView: View {
    @EnvironmentObject var services: ServiceContainer
    let webhook: Webhook
    @State private var showEditForm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Endpoint")
                            .font(.headline)
                        Spacer()
                        Text(webhook.isActive ? "Active" : "Inactive")
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(webhook.isActive ? Color.green.opacity(0.15) : Color.gray.opacity(0.15))
                            .foregroundStyle(webhook.isActive ? .green : .gray)
                            .clipShape(Capsule())
                    }

                    Text(webhook.subscriberUrl)
                        .font(.subheadline.monospaced())
                        .foregroundStyle(.blue)

                    HStack {
                        Button {
                            UIPasteboard.general.string = webhook.subscriberUrl
                        } label: {
                            Label("Copy URL", systemImage: "doc.on.doc")
                                .font(.caption)
                        }
                    }
                }
                .cardStyle()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Event Triggers")
                        .font(.headline)

                    if let triggers = webhook.eventTriggers, !triggers.isEmpty {
                        FlowLayout(spacing: 8) {
                            ForEach(triggers, id: \.self) { trigger in
                                Text(trigger.replacingOccurrences(of: "_", with: " ").capitalized)
                                    .font(.caption)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .cardStyle()

                if let createdAt = webhook.createdAt {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Info")
                            .font(.headline)
                        DetailRow(icon: "calendar", label: "Created", value: createdAt.formattedAsDate)
                        DetailRow(icon: "key", label: "Secret", value: webhook.secret != nil ? "Configured" : "None")
                    }
                    .cardStyle()
                }
            }
            .padding()
        }
        .navigationTitle("Webhook")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showEditForm = true }
            }
        }
        .sheet(isPresented: $showEditForm) {
            NavigationStack {
                WebhookFormView(webhook: webhook)
                    .environmentObject(services)
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }

        return (positions, CGSize(width: maxX, height: y + rowHeight))
    }
}
