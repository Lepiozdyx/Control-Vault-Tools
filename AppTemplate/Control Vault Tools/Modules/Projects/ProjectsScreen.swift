import SwiftUI
import SwiftData

struct ProjectsScreen: View {
    @Query(sort: \Project.name) var projects: [Project]
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        ZStack {
            Image(.bg)
                .resizable()
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Projects")
                            .font(.system(size: 26.fitH, weight: .medium))
                            .foregroundColor(.white)
                        Text("Total: \(projects.count) projects")
                            .font(.system(size: 16.fitH, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Button(action: {
                        Router.shared.presentSwiftUIView(CreateProjectSheet())
                    }) {
                        Text("+ New")
                            .font(.system(size: 20.fitH, weight: .medium))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.appOrange)
                            .cornerRadius(12.fitH)
                    }
                }
                
                if projects.isEmpty {
                    Image(.noProj)
                        .resizable()
                        .scaledToFit()
                        .padding()
                } else {
                    ScrollView {
                        ForEach(projects, id: \.id) { project in
                            ProjectRowView(project: project)
                        }
                        Spacer(minLength: 150.fitH)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 16.fitW)
            .padding(.top, 60.fitH)
        }
    }
}

struct ProjectRowView: View {
    var project: Project
    @Environment(\.modelContext) private var modelContext
    
    var topImage: Image {
        project.status == .completed ? .init(.projCompleted) : .init(.projActive)
    }
    
    var projStatus: Image {
        project.status == .completed ? .init(.completedT) : .init(.activeT)
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Button(action: {
                    Router.shared.presentSwiftUIView(CreateProjectSheet(project: project))
                }) {
                    topImage
                        .resizable()
                        .scaledToFit()
                        .frame(height: 44.fitH)
                }
                Spacer()
                projStatus
                    .resizable()
                    .scaledToFit()
                    .frame(height: 28.fitH)
                Image(.pen)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 28.fitH)
            }
            
            Text(project.name)
                .font(.system(size: 26.fitH, weight: .medium))
                .foregroundColor(.white)
            
            HStack {
                Image(.hours)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 28.fitH)
                Text(project.totalTime.formatted())
                    .font(.system(size: 14.fitH, weight: .medium))
                    .foregroundColor(.white)
            }
            HStack {
                Image(.tools)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 28.fitH)
                Text("\(project.tools.count) tools")
                    .font(.system(size: 14.fitH, weight: .medium))
                    .foregroundColor(.white)
            }
            
            Color.gray.opacity(0.5).frame(height: 1)
            
            Text("In use:")
                .font(.system(size: 14.fitH, weight: .medium))
                .foregroundColor(.gray)
            
            if project.tools.isEmpty {
                HStack {
                    Spacer()
                    Text("No tools used")
                        .font(.system(size: 14.fitH, weight: .medium))
                        .foregroundColor(.gray)
                    Spacer()
                }
            }
            
            ForEach(project.tools, id: \.id) { tool in
                HStack {
                    Text(" • ")
                        .font(.system(size: 16.fitH, weight: .heavy))
                        .foregroundColor(.appOrange)
                    Text(tool.name)
                        .font(.system(size: 16.fitH, weight: .medium))
                        .foregroundColor(.white)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.black)
        .cornerRadius(20.fitH)
    }
}

#Preview {
    ProjectsScreen()
}
