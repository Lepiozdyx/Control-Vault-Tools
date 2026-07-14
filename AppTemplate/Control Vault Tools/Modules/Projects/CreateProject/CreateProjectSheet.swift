import SwiftUI
import SwiftData

// MARK: - CreateProjectViewModel

@MainActor
@Observable
class CreateProjectViewModel {
    var project: Project?
    var name: String = ""
    var status: ProjectStatus = .active
    var totalTime: Double = 0.0
    var tools: [Tool] = []

    var modelContext: ModelContext = AppDataContainer.shared.mainContext

    // Все инструменты из базы
    var allTools: [Tool] {
        (try? modelContext.fetch(FetchDescriptor<Tool>(sortBy: [SortDescriptor(\.name)]))) ?? []
    }

    init(project: Project? = nil) {
        self.project = project
        if let project = project {
            self.name = project.name
            self.status = project.status
            self.totalTime = project.totalTime
            self.tools = project.tools
        }
    }

    func save() {
        if project == nil {
            let newProject = Project(
                name: name,
                statusRow: status.rawValue,
                totalTime: totalTime,
                tools: tools
            )
            modelContext.insert(newProject)
            self.project = newProject
        } else if let project = project {
            project.name = name
            project.statusRow = status.rawValue
            project.totalTime = totalTime
            project.tools = tools
            // SwiftData сохранит изменения автоматически
        }
    }

    func removeToolFromProject(tool: Tool) {
        tools.removeAll { $0.id == tool.id }
    }

    func updateToolUsedTime(tool: Tool, time: Double) {
        if let idx = tools.firstIndex(where: { $0.id == tool.id }) {
            tools[idx].used = time
        }
    }
}

// MARK: - CreateProjectSheet

struct CreateProjectSheet: View {
    @Bindable var viewModel: CreateProjectViewModel
    @State private var resourceText: String = ""
    @State private var toolUsageTexts: [UUID: String] = [:]
    @State private var showingToolPicker: Bool = false

    init(project: Project? = nil) {
        self.viewModel = CreateProjectViewModel(project: project)
    }

    var title: String {
        viewModel.project == nil ? "Create Project" : "Edit Project"
    }

    var body: some View {
        ZStack {
            Color.appGray1.ignoresSafeArea()
            VStack(spacing: 18.fitH) {
                ScrollView {
                    header
                        .padding(.top)
                    content
                    footer
                }
                .scrollIndicators(.hidden)
            }
            .padding(.horizontal, 20.fitW)
        }
        .onAppear {
            if let project = viewModel.project {
                for tool in project.tools {
                    toolUsageTexts[tool.id] = String(format: "%g", tool.used)
                }
            }
            initializeToolUsageTextsIfNeeded()
        }
        .onChange(of: viewModel.tools) { _, _ in
            initializeToolUsageTextsIfNeeded()
        }
        .sheet(isPresented: $showingToolPicker) {
            ToolPickerViewModelSheet(viewModel: ToolPickerViewModel(
                allTools: viewModel.allTools,
                selectedTools: viewModel.tools,
                onAdd: { tool in
                    viewModel.tools.append(tool)
                    initializeToolUsageText(for: tool)
                    showingToolPicker = false
                }
            ))
            .presentationDragIndicator(.visible)
        }
    }

    private var footer: some View {
        VStack {
            Button(action: {
                viewModel.save()
                Router.shared.dismissSwiftUIView()
            }) {
                if viewModel.project == nil {
                    Image(.saveProj)
                        .resizable()
                        .scaledToFit()
                } else {
                    Image(.saveChanges)
                        .resizable()
                        .scaledToFit()
                }
            }
            Button(action: {
                Router.shared.dismissSwiftUIView()
            }) {
                Image(.cancell)
                    .resizable()
                    .scaledToFit()
            }
        }
    }

    private var content: some View {
        VStack(spacing: 0.fitH) {
            ZStack {
                Color.appGray2
                    .cornerRadius(22.fitH)
                VStack(alignment: .leading, spacing: 0) {
                    Group {
                        Text("Project Name")
                            .foregroundColor(.white)
                            .font(.headline)
                        StyledTextField(text: $viewModel.name, placeholder: "Enter project name")
                            .frame(height: 56.fitH)
                    }

                    Group {
                        Text("Status")
                            .foregroundColor(.white)
                            .font(.headline)
                        Menu {
                            ForEach(ProjectStatus.allCases, id: \.self) { s in
                                Button(action: { viewModel.status = s }) {
                                    Text(s.rawValue.capitalized)
                                }
                            }
                        } label: {
                            HStack {
                                Text(viewModel.status.rawValue.capitalized)
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 12.fitW)
                            .padding(.vertical, 12.fitH)
                            .background(Color.black)
                            .cornerRadius(12.fitH)
                        }
                        .menuStyle(BorderlessButtonMenuStyle())
                    }
                    .padding(.top)

                    Group {
                        Text("Total time (hours)")
                            .foregroundColor(.white)
                            .font(.headline)

                        StyledTextField(text: Binding(
                            get: { resourceText },
                            set: { new in
                                resourceText = new
                                viewModel.totalTime = Double(new.replacingOccurrences(of: ",", with: ".")) ?? 0.0
                            }),
                        placeholder: "0.0")
                        .keyboardType(.decimalPad)
                        .frame(height: 40.fitH)
                    }
                    .padding(.top)
                }
                .padding()
            }

            ZStack {
                Color.appGray2.cornerRadius(22.fitH)
                VStack {
                    HStack {
                        Text("Tools")
                            .font(.system(size: 20.fitH, weight: .medium))
                            .foregroundColor(.white)
                        Spacer()
                        Button(action: {
                            showingToolPicker = true
                        }) {
                            Text("+ Add")
                                .font(.system(size: 20.fitH, weight: .medium))
                                .foregroundColor(.gray)
                                .padding()
                                .background(Color.black)
                                .cornerRadius(12.fitH)
                        }
                    }
                    VStack(spacing: 12.fitH) {
                        if viewModel.tools.isEmpty {
                            Text("No tools added")
                                .foregroundColor(.gray)
                                .padding()
                        } else {
                            ForEach(viewModel.tools, id: \.id) { tool in
                                VStack(alignment: .leading, spacing: 8.fitH) {
                                    HStack {
                                        HStack {
                                            Text(tool.name)
                                                .foregroundColor(.white)
                                                .padding(.leading)
                                            Spacer()
                                        }
                                        .frame(height: 48.fitH)
                                        .background(Color.black)
                                        .cornerRadius(12.fitH)
                                        Spacer()
                                        Button(action: {
                                            viewModel.removeToolFromProject(tool: tool)
                                            toolUsageTexts[tool.id] = nil
                                        }) {
                                            Image(.deleteButton)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 48.fitW, height: 48.fitH)
                                        }
                                    }
                                    .padding(.horizontal)
                                    .padding(.top, 8.fitH)

                                    HStack {
                                        StyledTextField(
                                            text: usageBinding(for: tool),
                                            placeholder: "Hours tool used"
                                        )
                                        .keyboardType(.decimalPad)
                                        .frame(maxWidth: .infinity)
                                        .padding(.horizontal)
                                    }
                                    .padding(.bottom, 8.fitH)
                                }
                                .background(Color.appGray1.cornerRadius(12.fitH))
                                .padding(.horizontal, 8.fitW)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding()
            }
            .padding(.top)
        }
    }

    private var header: some View {
        HStack {
            Text(title)
                .font(.system(size: 26.fitH, weight: .medium))
                .foregroundColor(.white)
            Spacer()
            Button(action: { Router.shared.dismissSwiftUIView() }) {
                Image(.backButton)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44.fitW, height: 44.fitH)
            }
        }
    }

    // MARK: - Helpers

    private func usageBinding(for tool: Tool) -> Binding<String> {
        Binding<String>(
            get: { toolUsageTexts[tool.id] ?? String(format: "%g", tool.used) },
            set: { newValue in
                toolUsageTexts[tool.id] = newValue
                let normalized = newValue.replacingOccurrences(of: ",", with: ".")
                let parsed = Double(normalized) ?? 0.0
                viewModel.updateToolUsedTime(tool: tool, time: parsed)
            }
        )
    }

    private func initializeToolUsageText(for tool: Tool) {
        if toolUsageTexts[tool.id] == nil {
            toolUsageTexts[tool.id] = String(format: "%g", tool.used)
        }
    }

    private func initializeToolUsageTextsIfNeeded() {
        for t in viewModel.tools {
            if toolUsageTexts[t.id] == nil {
                initializeToolUsageText(for: t)
            }
        }
    }
}

// MARK: - ToolPickerViewModel и Sheet

@Observable
class ToolPickerViewModel {
    var allTools: [Tool]
    var selectedTools: [Tool]
    var onAdd: (Tool) -> Void

    init(allTools: [Tool], selectedTools: [Tool], onAdd: @escaping (Tool) -> Void) {
        self.allTools = allTools
        self.selectedTools = selectedTools
        self.onAdd = onAdd
    }

    var availableTools: [Tool] {
        allTools.filter { tool in
            !selectedTools.contains(where: { $0.id == tool.id })
        }
    }
}

struct ToolPickerViewModelSheet: View {
    @Bindable var viewModel: ToolPickerViewModel

    var body: some View {
        ZStack {
            Color.appGray1.ignoresSafeArea()
            VStack {
                ScrollView {
                    ForEach(viewModel.availableTools, id: \.id) { tool in
                        Button(action: {
                            viewModel.onAdd(tool)
                        }) {
                            Text(tool.name)
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.appGray2)
                                .cornerRadius(16.fitH)
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
    }
}
