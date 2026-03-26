import Foundation
import AppIntents
import SwiftData

struct AddPatientIntent: AppIntent {
    static var title: LocalizedStringResource = "Adicionar Paciente"
    static var description = IntentDescription("Adiciona um novo paciente ao banco de dados do PsiManager.")
    
    @Parameter(title: "Nome do Paciente")
    var name: String
    
    @Parameter(title: "Contato (Opcional)", default: "")
    var contact: String
    
    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let schema = Schema([
            Patient.self,
            Session.self,
            AnamnesisTemplate.self
        ])
        
        do {
            let container = try ModelContainer(for: schema)
            let context = ModelContext(container)
            
            let newPatient = Patient(name: name, contact: contact)
            context.insert(newPatient)
            try context.save()
            
            return .result(value: "Paciente \(name) adicionado com sucesso ao PsiManager!")
        } catch {
            return .result(value: "Ops! Ocorreu um erro ao adicionar o paciente.")
        }
    }
}

struct PsiManagerShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AddPatientIntent(),
            phrases: [
                "Adicionar paciente no \(.applicationName)",
                "Novo paciente no \(.applicationName)"
            ],
            shortTitle: "Adicionar Paciente",
            systemImageName: "person.crop.circle.badge.plus"
        )
    }
}
