import SwiftUI
import SwiftData
import Foundation
import Combine

// MARK: - DashboardViewModel

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var completedCount: Int = 0
    @Published var totalProjects: Int = 0
    @Published var averageTimePerProject: Double = 0
    @Published var recentProjects: [ProjectRow] = []
    @Published var toolsRequireAttention: [ToolAttentionRow] = []
    @Published var loading: Bool = false

    struct ProjectRow: Identifiable {
        let id: UUID
        let name: String
        let toolsCount: Int
        let totalTime: Double
        let status: ProjectStatus
    }

    struct ToolAttentionRow: Identifiable {
        let id: UUID
        let name: String
        let percent: Int
        let used: Double
        let resource: Double
    }

    init() {}

    func load() async {
        loading = true
        defer { loading = false }
        let context = AppDataContainer.shared.mainContext
        do {
            let projects = try context.fetch(FetchDescriptor<Project>())
            let tools = try context.fetch(FetchDescriptor<Tool>())

            // Basic project stats
            let total = projects.count
            let completed = projects.filter { $0.status == .completed }.count
            let avgTime = total > 0 ? projects.map { $0.totalTime }.reduce(0, +) / Double(total) : 0.0

            // Recent projects (by totalTime desc, up to 6)
            let sortedProjects = projects.sorted { $0.totalTime > $1.totalTime }
            let recent = Array(sortedProjects.prefix(6)).map { p in
                ProjectRow(id: p.id, name: p.name, toolsCount: p.tools.count, totalTime: p.totalTime, status: p.status)
            }

            // Tools requiring attention (used/resource >= 1%)
            let attention = tools.compactMap { t -> ToolAttentionRow? in
                guard t.resource > 0 else { return nil }
                let used = t.used
                let percentD = (used / t.resource) * 100.0
                guard percentD >= 1 else { return nil } // skip trivial
                return ToolAttentionRow(id: t.id, name: t.name, percent: Int(round(percentD)), used: used, resource: t.resource)
            }
            .sorted { $0.percent > $1.percent }
            .prefix(5)

            await MainActor.run {
                self.completedCount = completed
                self.totalProjects = total
                self.averageTimePerProject = avgTime
                self.recentProjects = recent
                self.toolsRequireAttention = Array(attention)
            }
        } catch {
            print("[DashboardViewModel] load error:", error)
            await MainActor.run {
                self.completedCount = 0
                self.totalProjects = 0
                self.averageTimePerProject = 0
                self.recentProjects = []
                self.toolsRequireAttention = []
            }
        }
    }
}

// MARK: - MainScreen view

struct MainScreen: View {
    @StateObject private var vm = DashboardViewModel()
    var onShowAllProjects: () -> Void = {}

    var body: some View {
        ZStack {
            Image(.bg)
                .resizable()
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    header

                    VStack(spacing: 14) {
                        ProjectsProgressCard(
                            completed: vm.completedCount,
                            total: vm.totalProjects,
                            progress: vm.totalProjects > 0 ? Double(vm.completedCount) / Double(vm.totalProjects) : 0.0
                        )

                        AverageTimeCard(averageHours: vm.averageTimePerProject)
                    }
                    .padding(.top, 12)

                    RecentProjectsSection(
                        projects: vm.recentProjects,
                        onShowAllProjects: onShowAllProjects
                    )

                    ToolsAttentionSection(rows: vm.toolsRequireAttention)

                    Spacer(minLength: 150)
                }
                .padding(.horizontal, 18)
                .padding(.top, 56)
            }
        }
        .task {
            await vm.load()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Dashboard")
                .font(.system(size: 34, weight: .regular, design: .monospaced))
                .foregroundColor(.white)

            Text("\"You don't manage the workshop until you know what's working — and for how long\"")
                .foregroundColor(.gray)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}


// MARK: - UI Components

private struct CardBackground<Content: View>: View {
    var content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .cornerRadius(16)
            content
                .padding(16)
        }
    }
}

private struct ProjectsProgressCard: View {
    let completed: Int
    let total: Int
    let progress: Double

    var body: some View {
        CardBackground {
            HStack(alignment: .top, spacing: 12) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(LinearGradient(colors: [Color.orange, Color.red], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                    .overlay(Image(systemName: "checkmark.circle").foregroundColor(.white))

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(completed)/\(total)")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        Text("")
                    }

                    Text("Projects completed")
                        .foregroundColor(.gray)
                        .font(.subheadline)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.gray.opacity(0.25))
                                .frame(height: 8)

                            Capsule()
                                .fill(LinearGradient(colors: [Color.orange, Color.red], startPoint: .leading, endPoint: .trailing))
                                .frame(width: max(6, geo.size.width * CGFloat(progress)), height: 8)
                        }
                    }
                    .frame(height: 16)
                    .padding(.top, 8)
                }
            }
        }
        .frame(height: 110)
    }
}

private struct AverageTimeCard: View {
    let averageHours: Double

    var body: some View {
        CardBackground {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(LinearGradient(colors: [Color.orange, Color.red], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                    .overlay(Image(systemName: "clock").foregroundColor(.white))

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(String(format: "%.1f", averageHours))
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        Text("h")
                            .foregroundColor(.white)
                            .font(.headline)
                    }

                    Text("Average time per project")
                        .foregroundColor(.gray)
                        .font(.subheadline)
                }

                Spacer()
            }
        }
        .frame(height: 100)
    }
}

private struct RecentProjectsSection: View {
    let projects: [DashboardViewModel.ProjectRow]
    var onShowAllProjects: () -> Void = {}

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Recent projects")
                    .foregroundColor(.white)
                    .font(.headline)
                Spacer()
                Button(action: onShowAllProjects) {
                    Text("All →")
                        .foregroundColor(.orange)
                        .font(.subheadline)
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 8) {
                if projects.isEmpty {
                    CardBackground {
                        Text("No recent projects")
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                    }
                    .frame(height: 80)
                } else {
                    ForEach(projects) { p in
                        RecentProjectRow(row: p)
                    }
                }
            }
        }
    }
}

private struct RecentProjectRow: View {
    let row: DashboardViewModel.ProjectRow

    var statusColor: Color {
        row.status == .completed ? Color.gray.opacity(0.6) : Color.green
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(row.name)
                    .foregroundColor(.white)
                    .font(.system(size: 16, weight: .semibold))
                Text("\(row.toolsCount) tools")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Text(String(format: "%.1f h", row.totalTime))
                    .foregroundColor(.white)
                Text(row.status == .completed ? "Completed" : "Active")
                    .font(.caption2)
                    .foregroundColor(.white)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 10)
                    .background(statusColor)
                    .cornerRadius(12)
            }
        }
        .padding(12)
        .background(Color.black.opacity(0.25))
        .cornerRadius(12)
    }
}

private struct ToolsAttentionSection: View {
    let rows: [DashboardViewModel.ToolAttentionRow]

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Tools requiring attention")
                    .foregroundColor(.white)
                    .font(.headline)
                Spacer()
            }

            if rows.isEmpty {
                CardBackground {
                    Text("All tools are OK")
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }
                .frame(height: 80)
            } else {
                VStack(spacing: 8) {
                    ForEach(rows) { r in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(r.name).foregroundColor(.white)
                                Text(String(format: "%.1f / %.0f h used", r.used, r.resource))
                                    .foregroundColor(.gray)
                                    .font(.caption)
                            }
                            Spacer()
                            Text("\(r.percent)%")
                                .foregroundColor(.white)
                                .bold()
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.red.opacity(0.9))
                                .cornerRadius(8)
                        }
                        .padding(12)
                        .background(Color.black.opacity(0.25))
                        .cornerRadius(12)
                    }
                }
            }
        }
    }
}
