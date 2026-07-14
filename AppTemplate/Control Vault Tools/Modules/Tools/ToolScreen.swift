import SwiftUI
import SwiftData

struct ToolScreen: View {
    @Query(sort: \Tool.name) var tools: [Tool]
    @Query var projects: [Project]
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ZStack {
            Image(.bg)
                .resizable()
                .ignoresSafeArea()
                
            VStack {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Tools")
                            .font(.system(size: 34, weight: .regular, design: .monospaced))
                            .foregroundColor(.white)
                        Text("Total: \(tools.count) tools")
                            .font(.system(size: 16.fitH, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        Router.shared.presentSwiftUIView(CreateToolSheet())
                    }) {
                        Text("+ New")
                            .font(.system(size: 20.fitH, weight: .medium))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.appOrange)
                            .cornerRadius(12.fitH)
                    }
                }
                
                if tools.isEmpty {
                    Image(.noTools)
                        .resizable()
                        .scaledToFit()
                        .padding()
                } else {
                    ScrollView {
                        ForEach(tools, id: \.id) { tool in
                            // Фильтрация проектов по наличию tool
                            let projectsUsing = projects.filter { $0.tools.contains(where: { $0.id == tool.id }) }
                            ToolRowView(tool: tool, projectsUsing: projectsUsing)
                        }
                        Spacer(minLength: 150.fitH)
                    }
                    .padding(.top)
                }
                
                Spacer()
            }
            .padding(.horizontal, 16.fitW)
            .padding(.top, 16)
        }
    }
}
