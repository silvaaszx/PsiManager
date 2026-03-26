import Foundation
import SwiftData

@Model
final class Session {
    var id: UUID
    var date: Date
    var isPaid: Bool
    
    // O prontuário clínico sensível do paciente para esta sessão.
    var clinicalNotes: String
    
    // Feature 4: Tags de categorização da sessão
    var tags: [String]
    
    // Relação com o Paciente
    var patient: Patient?
    
    init(date: Date, isPaid: Bool = false, clinicalNotes: String = "", tags: [String] = []) {
        self.id = UUID()
        self.date = date
        self.isPaid = isPaid
        self.clinicalNotes = clinicalNotes
        self.tags = tags
    }
}
