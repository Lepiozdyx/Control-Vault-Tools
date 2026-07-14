import SwiftUI
import SwiftData
import Foundation
import Combine

// MARK: - StatScreen

struct StatScreen: View {
    @StateObject private var vm = StatsViewModel()

    var body: some View {
        ZStack {
            Image(.bg)
                .resizable()
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    header

                    // Top 5 card
                    card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Top 5 tools by projects")
                                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                                .foregroundColor(.white)

                            if vm.loading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 20)
                            } else if vm.isEmptyState {
                                Spacer(minLength: 8)
                                Text("No data available yet")
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.vertical, 20)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(vm.topTools) { t in
                                        TopToolRow(model: t)
                                    }
                                }
                                .padding(.vertical, 6)
                            }
                        }
                    }

                    // Insights card
                    card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Insights")
                                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                                .foregroundColor(.white)

                            if vm.loading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 20)
                            } else if vm.isEmptyState {
                                Spacer(minLength: 8)
                                Text("No data available yet")
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.vertical, 20)
                            } else {
                                VStack(spacing: 12) {
                                    if let most = vm.insights.mostActiveTool {
                                        InsightRow(title: "Most active tool", subtitle: most, accent: .orange)
                                    }
                                    if let avg = vm.insights.averageProjectTime {
                                        InsightRow(title: "Average project time", subtitle: String(format: "%.1f hours", avg), accent: .init(red: 0.2, green: 0.2, blue: 0.25))
                                    }
                                    if vm.insights.requireAttentionCount > 0 {
                                        InsightRow(title: "Require attention", subtitle: "\(vm.insights.requireAttentionCount) tool(s) with wear over 70%", accent: .red)
                                    }
                                }
                                .padding(.vertical, 6)
                            }
                        }
                    }

                    // Bar chart card
                    card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tool usage (hours)")
                                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                                .foregroundColor(.white)

                            if vm.loading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 20)
                            } else if vm.isEmptyState {
                                Spacer(minLength: 8)
                                Text("No data available yet")
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.vertical, 20)
                            } else {
                                BarChartWithYAxis(entries: vm.bars)
                                    .frame(height: 220)
                                    .padding(.vertical, 8)
                            }
                        }
                    }

                    Spacer(minLength: 150)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
        }
        .task {
            await vm.load()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Statistics")
                .font(.system(size: 34, weight: .regular, design: .monospaced))
                .foregroundColor(.white)
            Text("Analysis of tool usage and work efficiency")
                .foregroundColor(.gray)
                .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ZStack {
            Color.black.opacity(0.6)
                .cornerRadius(16)
            content()
                .padding(16)
        }
        .shadow(color: .black.opacity(0.6), radius: 8, x: 0, y: 4)
    }
}

// MARK: - StatsViewModel

@MainActor
final class StatsViewModel: ObservableObject {
    @Published var loading: Bool = false
    @Published var topTools: [TopTool] = []
    @Published var insights: Insights = .empty
    @Published var bars: [BarEntry] = []

    var isEmptyState: Bool {
        !loading && topTools.isEmpty
    }

    func load() async {
        loading = true
        let context = AppDataContainer.shared.mainContext
        do {
            let projects = try context.fetch(FetchDescriptor<Project>())
            let tools = try context.fetch(FetchDescriptor<Tool>())

            // Top 5 tools by projects count
            var toolProjectCounts: [UUID: Int] = [:]
            for project in projects {
                for tool in project.tools {
                    toolProjectCounts[tool.id, default: 0] += 1
                }
            }
            let totalProjects = projects.count
            let sortedToolIds = toolProjectCounts.sorted { $0.value > $1.value }
            let top5Ids = Array(sortedToolIds.prefix(5))
            var rank = 1
            let topToolModels: [TopTool] = top5Ids.compactMap { pair in
                if let tool = tools.first(where: { $0.id == pair.key }) {
                    let percent = totalProjects > 0 ? Int((Double(pair.value) / Double(totalProjects)) * 100) : 0
                    let model = TopTool(rank: rank, tool: tool, projectCount: pair.value, percentOfProjects: percent)
                    rank += 1
                    return model
                }
                return nil
            }
            // Insights
            let mostActiveToolName: String? = topToolModels.first?.tool.name
            let avgProjectTime: Double? = totalProjects > 0 ? projects.map { $0.totalTime }.reduce(0.0, +) / Double(totalProjects) : nil
            let requireAttentionCount = tools.filter { $0.usedPercent >= 70 }.count
            let insights = Insights(
                mostActiveTool: mostActiveToolName,
                averageProjectTime: avgProjectTime,
                requireAttentionCount: requireAttentionCount
            )

            // Bar entries: show usage hours for all top 5 tools
            let bars: [BarEntry] = topToolModels.map { t in
                BarEntry(
                    id: t.tool.id,
                    name: t.tool.name,
                    hours: t.tool.used,
                    color: .bar(for: t.rank)
                )
            }

            await MainActor.run {
                self.topTools = topToolModels
                self.insights = insights
                self.bars = bars
                self.loading = false
            }
        } catch {
            await MainActor.run {
                self.loading = false
                self.topTools = []
                self.insights = .empty
                self.bars = []
            }
        }
    }
}

// MARK: - Data Models

struct TopTool: Identifiable {
    var id: UUID { tool.id }
    let rank: Int
    let tool: Tool
    let projectCount: Int
    let percentOfProjects: Int
}

struct Insights {
    let mostActiveTool: String?
    let averageProjectTime: Double?
    let requireAttentionCount: Int
    static let empty = Insights(mostActiveTool: nil, averageProjectTime: nil, requireAttentionCount: 0)
}

struct BarEntry: Identifiable {
    let id: UUID
    let name: String
    let hours: Double
    let color: [ColorStop]
}

struct ColorStop {
    let color: Color
    let location: Double
}

extension Array where Element == ColorStop {
    static func bar(for rank: Int) -> [ColorStop] {
        switch rank {
        case 1:
            return [
                ColorStop(color: .orange, location: 0.0),
                ColorStop(color: .red, location: 1.0)
            ]
        case 2:
            return [
                ColorStop(color: .red.opacity(0.9), location: 0.0),
                ColorStop(color: .orange.opacity(0.9), location: 1.0)
            ]
        default:
            return [
                ColorStop(color: .gray.opacity(0.6), location: 0.0),
                ColorStop(color: .gray.opacity(0.4), location: 1.0)
            ]
        }
    }
}

// MARK: - Row Views

private struct TopToolRow: View {
    let model: TopTool

    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(rankBackground)
                    .frame(width: 36, height: 36)
                Text("\(model.rank)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(model.tool.name)
                    .foregroundColor(.white)
                    .font(.body)
                Text("\(model.projectCount) project\(model.projectCount == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()
            Text("\(model.percentOfProjects)%")
                .foregroundColor(.white)
                .font(.subheadline)
        }
        .padding(10)
        .background(Color.black.opacity(0.25))
        .cornerRadius(10)
    }

    private var rankBackground: LinearGradient {
        if model.rank == 1 {
            return LinearGradient(colors: [Color.orange, Color.red], startPoint: .topLeading, endPoint: .bottomTrailing)
        } else if model.rank == 2 {
            return LinearGradient(colors: [Color.red.opacity(0.9), Color.orange.opacity(0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
        } else {
            return LinearGradient(colors: [Color.gray.opacity(0.6), Color.gray.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

private struct InsightRow: View {
    let title: String
    let subtitle: String
    let accent: Color

    var body: some View {
        HStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 8)
                .fill(LinearGradient(colors: [accent.opacity(0.9), accent.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 44, height: 44)
                .overlay(Image(systemName: "chart.line.uptrend.xyaxis").foregroundColor(.white))

            VStack(alignment: .leading, spacing: 4) {
                Text(title).foregroundColor(.white).font(.body)
                Text(subtitle).foregroundColor(.gray).font(.caption)
            }
            Spacer()
        }
        .padding(10)
        .background(Color.black.opacity(0.12))
        .cornerRadius(10)
    }
}

// MARK: - Bar Chart

private struct BarChartView: View {
    let entries: [BarEntry]
    
    private var maxHours: Double {
        max(1.0, entries.map { $0.hours }.max() ?? 1.0)
    }
    
    var body: some View {
        GeometryReader { geo in
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(entries) { entry in
                    VStack {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.black.opacity(0.15))
                                .frame(height: geo.size.height * 0.78)

                            RoundedRectangle(cornerRadius: 6)
                                .fill(LinearGradient(gradient: Gradient(stops: gradientStops(from: entry.color)),
                                                     startPoint: .top, endPoint: .bottom))
                                .frame(height: barHeight(for: entry, totalHeight: geo.size.height * 0.78))
                                .padding(.bottom, 0)
                        }
                        .frame(height: geo.size.height * 0.78)

                        Text(entry.name)
                            .foregroundColor(.white)
                            .font(.caption)
                            .lineLimit(1)
                            .frame(width: max(40, geo.size.width / CGFloat(max(5, entries.count)) - 6))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.horizontal, 8)
        }
    }
    
    private func barHeight(for entry: BarEntry, totalHeight: CGFloat) -> CGFloat {
        let ratio = CGFloat(entry.hours / maxHours)
        return max(6, totalHeight * ratio)
    }
    
    private func gradientStops(from stops: [ColorStop]) -> [Gradient.Stop] {
        stops.map { Gradient.Stop(color: $0.color, location: CGFloat($0.location)) }
    }
}

struct BarChartWithYAxis: View {
    let entries: [BarEntry]
    let ySteps: Int

    init(entries: [BarEntry], ySteps: Int = 5) {
        self.entries = entries
        self.ySteps = max(2, ySteps)
    }

    private var maxHours: Double {
        max(1.0, entries.map { $0.hours }.max() ?? 1.0)
    }

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 0) {
                VStack(spacing: 0) {
                    let chartHeight = geo.size.height * 0.78
                    let rowHeight = chartHeight / CGFloat(max(1, ySteps - 1))
                    Spacer(minLength: (geo.size.height - chartHeight) / 2.0)
                    ForEach((0..<ySteps).reversed(), id: \.self) { i in
                        let value = Double(i) * (maxHours / Double(max(1, ySteps - 1)))
                        HStack(spacing: 6) {
                            Text(value.formatted(.number.precision(.fractionLength((value.truncatingRemainder(dividingBy: 1.0) == 0) ? 0 : 1))))
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                                .frame(width: 36, alignment: .trailing)
                            Rectangle()
                                .fill(Color.white.opacity(0.06))
                                .frame(height: 1)
                                .frame(maxWidth: .infinity)
                        }
                        .frame(height: rowHeight, alignment: .center)
                    }
                    Spacer(minLength: 0)
                }
                .frame(width: 44.fitW)

                BarChartView(entries: entries)
                    .frame(width: geo.size.width - 56, height: geo.size.height)
            }
        }
    }
}
