import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var patients: [Patient]
    @Query(sort: \Session.date) private var allSessions: [Session]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // Header Cards
                        HStack(spacing: 16) {
                            MetricCard(title: "Pacientes Ativos",
                                       value: "\(patients.count)",
                                       icon: "person.2.fill",
                                       color: .sageGreen)
                            
                            let viewModel = MainViewModel(modelContext: modelContext)
                            let pending = viewModel.calculatePendingPayments(patients: patients)
                            MetricCard(title: "A Receber",
                                       value: String(format: "R$ %.2f", pending),
                                       icon: "dollarsign.circle.fill",
                                       color: .blue)
                        }
                        .padding(.horizontal)
                        
                        Text("Próximas Sessões")
                            .font(.title3)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        // Timeline View
                        let upcoming = upcomingSessions()
                        if upcoming.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "calendar.badge.clock")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray.opacity(0.5))
                                Text("Nenhuma sessão nos próximos 7 dias.")
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            VStack(spacing: 16) {
                                ForEach(upcoming) { session in
                                    if let patient = session.patient {
                                        NavigationLink(destination: SessionDetailView(session: session)) {
                                            TimelineSessionCard(session: session, patient: patient)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                withAnimation { modelContext.delete(session) }
                                            } label: {
                                                Label("Cancelar Sessão", systemImage: "trash")
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                    }
                    .padding(.vertical)
                    .safeAreaPadding(.bottom, 90) // Ajuste da TabBar flutuante
                }
            }
            .navigationTitle("Dashboard")
        }
    }
    
    private func upcomingSessions() -> [Session] {
        let now = Date()
        guard let nextWeek = Calendar.current.date(byAdding: .day, value: 7, to: now) else { return [] }
        
        return allSessions.filter { session in
            let isActive = session.patient?.isActive ?? false
            return session.date >= now && session.date <= nextWeek && isActive
        }
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .padding(8)
                    .background(color.opacity(0.15))
                    .clipShape(Circle())
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.heavy)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
    }
}

struct TimelineSessionCard: View {
    let session: Session
    let patient: Patient
    
    var body: some View {
        HStack(spacing: 16) {
            // Data verticalizer
            VStack {
                Text(getWeekday(date: session.date))
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.sageGreen)
                Text(getDay(date: session.date))
                    .font(.title3)
                    .fontWeight(.heavy)
            }
            .frame(width: 50)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(patient.name)
                    .font(.headline)
                
                HStack(spacing: 4) {
                    Image(systemName: "clock.fill")
                        .foregroundColor(.gray)
                    Text(session.date, style: .time)
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray.opacity(0.4))
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
    }
    
    private func getWeekday(date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "EEE"
        return formatter.string(from: date).uppercased()
    }
    
    private func getDay(date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd"
        return formatter.string(from: date)
    }
}
