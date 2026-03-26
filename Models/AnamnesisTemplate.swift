import Foundation
import SwiftData

@Model
final class AnamnesisTemplate {
    var id: UUID
    var title: String
    var contentTemplate: String
    
    init(title: String, contentTemplate: String) {
        self.id = UUID()
        self.title = title
        self.contentTemplate = contentTemplate
    }
}
