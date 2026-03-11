import SwiftUI

struct SidebarProjectRow: View {
    let project: SanityProject

    var body: some View {
        HStack(spacing: 10) {
            projectIcon

            VStack(alignment: .leading, spacing: 2) {
                Text(project.displayName)
                    .font(.body)
                    .lineLimit(1)

                if let host = project.studioHost, !host.isEmpty {
                    Text("\(host).sanity.studio")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }
        }
        .opacity(project.isActive ? 1.0 : 0.5)
        .help(project.isActive ? project.displayName : "\(project.displayName) (no studio host)")
    }

    private var projectIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(iconColor.opacity(0.15))
                .frame(width: 28, height: 28)

            Text(project.displayName.prefix(1).uppercased())
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(iconColor)
        }
    }

    private var iconColor: Color {
        let colors: [Color] = [.blue, .purple, .orange, .green, .pink, .teal, .indigo]
        let hash = abs(project.id.hashValue)
        return colors[hash % colors.count]
    }
}
