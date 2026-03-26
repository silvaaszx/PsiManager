import Foundation
import EventKit

final class CalendarIntegrationService {
    static let shared = CalendarIntegrationService()
    let eventStore = EKEventStore()
    
    // Solicita permissão e cria o evento
    func addSessionToCalendar(patientName: String, date: Date, completion: @escaping (Bool, String?) -> Void) {
        eventStore.requestWriteOnlyAccessToEvents { (granted, error) in
            guard granted else {
                completion(false, "Permissão Negada")
                return
            }
            
            let event = EKEvent(eventStore: self.eventStore)
            event.title = "Sessão: \(patientName)"
            event.startDate = date
            event.endDate = date.addingTimeInterval(3600) // 1 Hora de sessão padrão
            event.calendar = self.eventStore.defaultCalendarForNewEvents
            
            do {
                try self.eventStore.save(event, span: .thisEvent)
                completion(true, nil)
            } catch {
                completion(false, error.localizedDescription)
            }
        }
    }
}
