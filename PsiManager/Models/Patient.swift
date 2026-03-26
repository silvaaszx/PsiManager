import Foundation
import SwiftData

@Model
final class Patient {
    var id: UUID
    var name: String
    var contact: String
    var sessionValue: Double
    var defaultWeekday: Int // 1 = Sunday, 2 = Monday, etc.
    var defaultTime: Date? // Fase 3: Horário Padrão da sessão
    var isActive: Bool = true
    var createdAt: Date
    
    // Relacionamento um-para-muitos (Um paciente tem várias sessões)
    // Usamos cascade para que, se um paciente for deletado, suas sessões sejam também.
    @Relationship(deleteRule: .cascade, inverse: \Session.patient)
    var sessions: [Session]?
    
    init(name: String, contact: String = "", sessionValue: Double = 0.0, defaultWeekday: Int = 2, defaultTime: Date? = nil, isActive: Bool = true) {
        self.id = UUID()
        self.name = name
        self.contact = contact
        self.sessionValue = sessionValue
        self.defaultWeekday = defaultWeekday
        self.defaultTime = defaultTime
        self.isActive = isActive
        self.createdAt = Date()
    }
}
