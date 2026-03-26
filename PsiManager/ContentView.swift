import SwiftUI
import SwiftData

struct ContentView: View {
    init() {
        // Estilização da TabView para comportamento nativo e sólido (sem falhas de fundo)
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.doc.horizontal")
                }
            
            PatientListView()
                .tabItem {
                    Label("Pacientes", systemImage: "person.2.fill")
                }
                
            SettingsView()
                .tabItem {
                    Label("Ajustes", systemImage: "gearshape.fill")
                }
        }
        .accentColor(.sageGreen)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Patient.self, Session.self], inMemory: true)
}
