import SwiftUI
import SwiftData
import Observation

/// ViewModel principal responsável pela lógica de CRUD e coordenação com a Autenticação Biométrica.
/// Em arquiteturas modernas com SwiftData, Views usam @Query para ler os dados nativamente (reativo),
/// enquanto o ViewModel lida com injeções complexas, regras de negócio e ações de escrita.
@Observable
@MainActor
final class MainViewModel {
    
    // Serviço de Biometria
    var authManager = BiometricAuthManager()
    
    // Referência ao ModelContext do SwiftData para operações de escrita
    var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    // MARK: - Patient CRUD
    
    func addPatient(name: String, contact: String, sessionValue: Double, defaultWeekday: Int, defaultTime: Date?) {
        let newPatient = Patient(
            name: name,
            contact: contact,
            sessionValue: sessionValue,
            defaultWeekday: defaultWeekday,
            defaultTime: defaultTime
        )
        modelContext.insert(newPatient)
        saveChanges()
    }
    
    func deletePatient(_ patient: Patient) {
        modelContext.delete(patient)
        saveChanges()
    }
    
    // MARK: - Session CRUD
    
    func addSession(to patient: Patient, date: Date, template: AnamnesisTemplate?, syncToCalendar: Bool) {
        let notes = template?.contentTemplate ?? ""
        let newSession = Session(date: date, isPaid: false, clinicalNotes: notes, tags: [])
        patient.sessions?.append(newSession)
        saveChanges()
        
        if syncToCalendar {
            CalendarIntegrationService.shared.addSessionToCalendar(patientName: patient.name, date: date) { success, error in
                if !success {
                    print("Erro ao syncar calendário: \(error ?? "Desconhecido")")
                }
            }
        }
    }
    
    // MARK: - Sessões Recorrentes
    func generateRecurringSessions(patient: Patient, startMonth: Date, selectedWeekdays: Set<Int>, defaultTime: Date, syncToCalendar: Bool) {
        let calendar = Calendar.current
        
        let year = calendar.component(.year, from: startMonth)
        let month = calendar.component(.month, from: startMonth)
        
        guard let range = calendar.range(of: .day, in: .month, for: startMonth) else { return }
        
        let targetHours = calendar.component(.hour, from: defaultTime)
        let targetMinutes = calendar.component(.minute, from: defaultTime)
        
        for day in range {
            var components = DateComponents()
            components.year = year
            components.month = month
            components.day = day
            
            if let date = calendar.date(from: components) {
                let weekday = calendar.component(.weekday, from: date)
                
                // Swift's calendar weekdays: 1 = Domingo, 2 = Segunda...
                if selectedWeekdays.contains(weekday) {
                    var timeComponents = calendar.dateComponents([.year, .month, .day], from: date)
                    timeComponents.hour = targetHours
                    timeComponents.minute = targetMinutes
                    
                    if let finalDate = calendar.date(from: timeComponents) {
                        let newSession = Session(date: finalDate, isPaid: false, clinicalNotes: "", tags: [])
                        patient.sessions?.append(newSession)
                        
                        if syncToCalendar {
                            CalendarIntegrationService.shared.addSessionToCalendar(patientName: patient.name, date: finalDate) { _, _ in }
                        }
                    }
                }
            }
        }
        
        saveChanges()
    }
    
    func deleteSession(_ session: Session) {
        modelContext.delete(session)
        saveChanges()
    }
    
    func togglePayment(for session: Session) {
        session.isPaid.toggle()
        saveChanges()
    }
    
    func updateClinicalNotes(for session: Session, notes: String) {
        session.clinicalNotes = notes
        saveChanges()
    }
    
    func addTag(to session: Session, tag: String) {
        if !tag.isEmpty && !session.tags.contains(tag) {
            session.tags.append(tag)
            saveChanges()
        }
    }
    
    func removeTag(_ tag: String, from session: Session) {
        session.tags.removeAll { $0 == tag }
        saveChanges()
    }
    
    // MARK: - Template CRUD
    
    func addTemplate(title: String, content: String) {
        let template = AnamnesisTemplate(title: title, contentTemplate: content)
        modelContext.insert(template)
        saveChanges()
    }
    
    func deleteTemplate(_ template: AnamnesisTemplate) {
        modelContext.delete(template)
        saveChanges()
    }
    
    // MARK: - Metrics Providers
    
    func calculatePendingPayments(patients: [Patient]) -> Double {
        var total: Double = 0
        for patient in patients {
            let pendingSessions = patient.sessions?.filter { !$0.isPaid } ?? []
            total += Double(pendingSessions.count) * patient.sessionValue
        }
        return total
    }
    
    // MARK: - Helpers
    
    private func saveChanges() {
        do {
            try modelContext.save()
        } catch {
            print("Erro ao salvar no SwiftData: \(error.localizedDescription)")
        }
    }
}
