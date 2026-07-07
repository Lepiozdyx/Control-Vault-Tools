import Foundation
import SwiftData

@Model
final class Tool {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String
    var purchaseDate: Date
    var statusRaw: String = Status.active.rawValue
    var resource: Double
    var used: Double

    init(
        id: UUID = UUID(),
        name: String,
        purchaseDate: Date,
        statusRaw: String = Status.active.rawValue,
        resource: Double,
        used: Double
    ) {
        self.id = id
        self.name = name
        self.purchaseDate = purchaseDate
        self.statusRaw = statusRaw
        self.resource = resource
        self.used = used
    }

    var status: Status {
        get { Status(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }
    var usedPercent: Double {
        guard resource > 0 else { return 0 }
        return (used / resource) * 100
    }
}

enum Status: String, CaseIterable, Codable {
    case active
    case reserve
    case toBeReplaced
}

@Model
final class Project {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String
    var statusRow: String = ProjectStatus.active.rawValue
    var totalTime: Double

    @Relationship var tools: [Tool] = []

    init(
        id: UUID = UUID(),
        name: String,
        statusRow: String = ProjectStatus.active.rawValue,
        totalTime: Double,
        tools: [Tool] = []
    ) {
        self.id = id
        self.name = name
        self.statusRow = statusRow
        self.totalTime = totalTime
        self.tools = tools
    }

    var status: ProjectStatus {
        get { ProjectStatus(rawValue: statusRow) ?? .active }
        set { statusRow = newValue.rawValue }
    }
}

enum ProjectStatus: String, CaseIterable, Codable {
    case active
    case completed
}
