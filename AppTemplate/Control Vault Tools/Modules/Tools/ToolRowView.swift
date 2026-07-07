import SwiftUI
import SwiftData

struct ToolRowView: View {
    let tool: Tool
    let projectsUsing: [Project]

    var colorPercent: Color {
        if tool.usedPercent <= 33 {
            return .green
        } else if tool.usedPercent <= 66 {
            return .yellow
        } else {
            return .red
        }
    }

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .top) {
                Button(action: {
                    let view = CreateToolSheet(tool: tool)
                    Router.shared.presentSwiftUIView(view)
                }) {
                    Image(.edit)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 44.fitH)
                }

                Spacer()

                Image(tool.status.rawValue)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 28.fitH)
                Image(.pen)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 28.fitH)
            }
            
            Text(tool.name)
                .font(.system(size: 26.fitH, weight: .medium))
                .foregroundColor(.white)
            
            HStack {
                Image(.calendar)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 28.fitH)
                Text(tool.purchaseDate.formatted(.dateTime.year().month().day()))
                    .font(.system(size: 14.fitH, weight: .regular))
                    .foregroundColor(.white)
            }
            
            HStack {
                Text("Wear")
                    .font(.system(size: 20.fitH, weight: .medium))
                    .foregroundColor(.gray)
                Spacer()
                Text("\(tool.usedPercent.formatted())%")
                    .font(.system(size: 20.fitH, weight: .semibold))
                    .foregroundColor(colorPercent)
            }
            
            ProgressView(value: Double(tool.usedPercent), total: 100)
                .tint(colorPercent)
                .scaleEffect(x: 1, y: 2, anchor: .center)
            
            Text("\(tool.used.formatted())/\(tool.resource.formatted()) hours")
                .font(.system(size: 14.fitH, weight: .regular))
                .foregroundColor(.gray)
            
            Color.gray.opacity(0.5).frame(height: 1).padding(.vertical)
            
            Text("In use:")
                .font(.system(size: 14.fitH, weight: .regular))
                .foregroundColor(.gray)
            
            if projectsUsing.isEmpty {
                HStack {
                    Spacer()
                    Text("Not used in any project")
                        .font(.system(size: 14.fitH, weight: .medium))
                        .foregroundColor(.gray)
                    Spacer()
                }
            } else {
                ForEach(projectsUsing, id: \.id) { project in
                    HStack {
                        Text(" • ")
                            .font(.system(size: 16.fitH, weight: .heavy))
                            .foregroundColor(.appOrange)
                        Text("\(project.name)")
                            .font(.system(size: 16.fitH, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.black)
        .cornerRadius(20.fitH)
    }
}
