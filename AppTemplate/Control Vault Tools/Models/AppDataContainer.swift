import Foundation
import SwiftData

@MainActor
final class AppDataContainer {
    static let shared = AppDataContainer()
    
    let container: ModelContainer
    
    private init() {
        do {
            container = try ModelContainer(
                for:
                    Tool.self,
                    Project.self,
                ProfileModel.self,
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
    
    var mainContext: ModelContext {
        container.mainContext
    }
}
