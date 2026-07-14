import SwiftUI
import SwiftData
import Observation

struct CreateToolSheet: View {
    @Bindable var viewModel: CreateToolViewModel
    
    @State private var showDatePicker = false
    @State private var resourceText: String = ""
    @State private var usedText: String = ""
    
    init(tool: Tool? = nil) {
        self.viewModel = CreateToolViewModel(tool: tool)
    }
    
    private var titleText: String {
        viewModel.tool == nil ? "New Tool" : "Edit Tool"
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd/MM/yyyy"
        return f
    }()

    var body: some View {
        ZStack {
            Color.appGray1.ignoresSafeArea()
            VStack(spacing: 18.fitH) {
                ScrollView {
                    header
                        .padding(.top)
                    content
                    Spacer()
                    actions
                }
                .scrollIndicators(.hidden)
            }
            .padding(.horizontal, 20.fitW)
            .onAppear {
                resourceText = formattedDouble(viewModel.resource)
                usedText = formattedDouble(viewModel.used)
            }
        }
    }

    private var header: some View {
        HStack {
            Text(titleText)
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

    private var content: some View {
        VStack(spacing: 0.fitH) {
            ZStack {
                Color.appGray2
                    .cornerRadius(22.fitH)
                VStack(alignment: .leading, spacing: 0) {
                    Group {
                        Text("Tool name")
                            .foregroundColor(.white)
                            .font(.headline)
                        StyledTextField(text: $viewModel.toolName, placeholder: "Enter tool name")
                            .frame(height: 56.fitH)
                    }

                    // Purchase date
                    Group {
                        Text("Purchase date")
                            .foregroundColor(.white)
                            .font(.headline)

                        HStack {
                            Button(action: { showDatePicker.toggle() }) {
                                HStack {
                                    Text(Self.dateFormatter.string(from: viewModel.purchaseDate))
                                        .foregroundColor(Color(white: 0.7))
                                    Spacer()
                                    Image(systemName: "calendar")
                                        .foregroundColor(.white)
                                        .font(.system(size: 20.fitW))
                                }
                                .padding(.horizontal, 12.fitW)
                                .padding(.vertical, 12.fitH)
                                .background(Color.black)
                                .cornerRadius(12.fitH)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .sheet(isPresented: $showDatePicker) {
                            VStack {
                                DatePicker("Purchase date",
                                           selection: Binding(get: { viewModel.purchaseDate },
                                                              set: { viewModel.purchaseDate = $0 }),
                                           displayedComponents: .date)
                                    .datePickerStyle(GraphicalDatePickerStyle())
                                    .padding()
                                Button("Done") { showDatePicker = false }
                                    .padding()
                            }
                            .presentationDetents([.medium, .large])
                            .presentationDragIndicator(.visible)
                        }
                    }
                    .padding(.top)

                    // Status
                    Group {
                        Text("Status")
                            .foregroundColor(.white)
                            .font(.headline)

                        Menu {
                            ForEach(Status.allCases, id: \.self) { s in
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
                        Text("Resource (hours)")
                            .foregroundColor(.white)
                            .font(.headline)

                        StyledTextField(text: Binding(
                            get: { resourceText },
                            set: { new in
                                resourceText = new
                                viewModel.resource = Double(new.replacingOccurrences(of: ",", with: ".")) ?? 0.0
                            }),
                            placeholder: "0.0")
                            .keyboardType(.decimalPad)
                            .frame(height: 40.fitH)

                        Text("Total tool resource")
                            .font(.footnote)
                            .foregroundColor(Color(white: 0.6))
                    }
                    .padding(.top)

                    Group {
                        Text("Used (hours)")
                            .foregroundColor(.white)
                            .font(.headline)

                        StyledTextField(text: Binding(
                            get: { usedText },
                            set: { new in
                                usedText = new
                                viewModel.used = Double(new.replacingOccurrences(of: ",", with: ".")) ?? 0.0
                            }),
                            placeholder: "0")
                            .keyboardType(.decimalPad)
                            .frame(height: 40.fitH)

                        Text("Hours already used")
                            .font(.footnote)
                            .foregroundColor(Color(white: 0.6))
                    }
                    .padding(.top)
                }
                .padding(22.fitW)
            }
        }
    }

    private var actions: some View {
        VStack {
            Button(action: {
                viewModel.save()
                Router.shared.dismissSwiftUIView()
            }) {
                if viewModel.tool == nil {
                    Image(.saveTool)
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

    private func formattedDouble(_ value: Double) -> String {
        if floor(value) == value {
            return String(format: "%.0f", value)
        } else {
            return String(format: "%.1f", value)
        }
    }
}

@MainActor
@Observable
class CreateToolViewModel {
    var tool: Tool?
    var toolName: String = ""
    var purchaseDate: Date = Date()
    var status: Status = .active
    var resource: Double = 0.0
    var used: Double = 0.0
    
    var context: ModelContext = AppDataContainer.shared.mainContext

    init(tool: Tool?) {
        self.tool = tool
        if let tool = tool {
            self.toolName = tool.name
            self.purchaseDate = tool.purchaseDate
            self.status = tool.status
            self.resource = tool.resource
            self.used = tool.used
        }
    }
    
    func save() {
        if tool == nil {
            let newTool = Tool(
                name: toolName,
                purchaseDate: purchaseDate,
                statusRaw: status.rawValue,
                resource: resource,
                used: used
            )
            context.insert(newTool)
            self.tool = newTool
        } else if let tool = tool {
            tool.name = toolName
            tool.purchaseDate = purchaseDate
            tool.statusRaw = status.rawValue
            tool.resource = resource
            tool.used = used
        }
    }
}
