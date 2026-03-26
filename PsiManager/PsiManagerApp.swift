import SwiftUI
import SwiftData

@main
struct PsiManagerApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Patient.self,
            Session.self,
            AnamnesisTemplate.self
        ])
        
        // Configuração do ModelConfiguration para usar armazenamento local
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            // Inicializamos o ModelContainer que gerencia a persistência
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        // Injeção do container SwiftData para que todas as @Query e Environment(\.modelContext) funcionem.
        .modelContainer(sharedModelContainer)
    }
}
