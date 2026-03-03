import SwiftUI

struct TeamDetailView: View {
    let team: Team

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 16) {
                        if let logoUrl = team.logoUrl, let url = URL(string: logoUrl) {
                            AsyncImage(url: url) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                Image(systemName: "person.3.fill")
                                    .foregroundStyle(Color.accentColor)
                            }
                            .frame(width: 60, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        } else {
                            Image(systemName: "person.3.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(Color.accentColor)
                                .frame(width: 60, height: 60)
                                .background(Color(.systemGray5))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(team.displayName)
                                .font(.title2.bold())

                            if let slug = team.slug {
                                Text("/\(slug)")
                                    .font(.subheadline.monospaced())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    if let bio = team.bio, !bio.isEmpty {
                        Text(bio)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .cardStyle()

                // Members
                VStack(alignment: .leading, spacing: 12) {
                    Text("Members (\(team.memberCount))")
                        .font(.headline)

                    if let members = team.members, !members.isEmpty {
                        ForEach(members) { member in
                            HStack(spacing: 12) {
                                if let avatarUrl = member.avatarUrl, let url = URL(string: avatarUrl) {
                                    AsyncImage(url: url) { image in
                                        image.resizable().scaledToFill()
                                    } placeholder: {
                                        memberAvatar(for: member)
                                    }
                                    .frame(width: 40, height: 40)
                                    .clipShape(Circle())
                                } else {
                                    memberAvatar(for: member)
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(member.displayName)
                                        .font(.subheadline.weight(.medium))
                                    if let email = member.email {
                                        Text(email)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()

                                Text(member.roleDisplayName)
                                    .font(.caption.weight(.medium))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(roleColor(member.role).opacity(0.15))
                                    .foregroundStyle(roleColor(member.role))
                                    .clipShape(Capsule())
                            }
                            .padding(.vertical, 4)
                        }
                    } else {
                        Text("No members")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .cardStyle()
            }
            .padding()
        }
        .navigationTitle("Team")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func memberAvatar(for member: TeamMember) -> some View {
        Text(String(member.displayName.prefix(1)).uppercased())
            .font(.headline)
            .foregroundStyle(.white)
            .frame(width: 40, height: 40)
            .background(Color.accentColor)
            .clipShape(Circle())
    }

    private func roleColor(_ role: String?) -> Color {
        switch role?.uppercased() {
        case "OWNER": return .purple
        case "ADMIN": return .blue
        default: return .green
        }
    }
}

#Preview {
    NavigationStack {
        TeamDetailView(team: Team(
            id: 1, name: "Engineering", slug: "engineering",
            bio: "Building great products", logoUrl: nil,
            members: [
                TeamMember(id: 1, name: "John Doe", email: "john@example.com", role: "OWNER", avatarUrl: nil, accepted: true),
                TeamMember(id: 2, name: "Jane Smith", email: "jane@example.com", role: "ADMIN", avatarUrl: nil, accepted: true),
                TeamMember(id: 3, name: "Bob Wilson", email: "bob@example.com", role: "MEMBER", avatarUrl: nil, accepted: true)
            ],
            isOrganization: false, parentId: nil
        ))
    }
}
