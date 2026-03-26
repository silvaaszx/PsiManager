import SwiftUI
import SwiftData

struct PatientListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Patient.name) private var patients: [Patient]
    @State private var showingAddPatient = false
    
    // Animação de entrada
    @State private var isAppearing = false
    
    // Cores das iniciais para gerar de forma sutil
    let cardColors: [Color] = [.sageGreen, .blue.opacity(0.8), .purple.opacity(0.8), .orange.opacity(0.8), .pink.opacity(0.8)]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                
                if patients.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "person.2.badge.gearshape.fill")
                            .font(.system(size: 70))
                            .foregroundColor(.sageGreen.opacity(0.8))
                        Text("Sua Cartela está Vazia")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        Text("Adicione pacientes para começar a gerenciar consultas, finanças e prontuários de forma segura.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        
                        Button(action: { showingAddPatient = true }) {
                            Text("Cadastrar Primeiro Paciente")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.sageGreen)
                                .cornerRadius(14)
                                .shadow(color: .sageGreen.opacity(0.3), radius: 10, y: 5)
                        }
                        .padding(.horizontal, 40)
                        .padding(.top, 10)
                    }
                    .opacity(isAppearing ? 1 : 0)
                    .offset(y: isAppearing ? 0 : 20)
                } else {
                    List {
                        ForEach(Array(patients.enumerated()), id: \.element.id) { index, patient in
                            ZStack {
                                PatientCard(patient: patient, color: cardColors[index % cardColors.count])
                                NavigationLink(destination: PatientDetailView(patient: patient)) {
                                    EmptyView()
                                }
                                .opacity(0)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        }
                        .onDelete(perform: deletePatients)
                        
                        Color.clear.frame(height: 90)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Pacientes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddPatient = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.sageGreen)
                    }
                }
            }
            .sheet(isPresented: $showingAddPatient) {
                AddPatientView()
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.6)) {
                    isAppearing = true
                }
            }
        }
    }
    
    // Delete handler for swipe-to-delete in the list
    private func deletePatients(at offsets: IndexSet) {
        for index in offsets {
            let patient = patients[index]
            modelContext.delete(patient)
        }
    }
}

struct PatientCard: View {
    let patient: Patient
    let color: Color
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Text(String(patient.name.prefix(1).uppercased()))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(patient.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                HStack {
                    Image(systemName: "phone.fill")
                        .font(.caption2)
                    Text(patient.contact.isEmpty ? "Sem contato" : patient.contact)
                        .font(.subheadline)
                }
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Indicador de Sessões
            VStack(alignment: .trailing, spacing: 4) {
                let sessionsCount = patient.sessions?.count ?? 0
                Text("\(sessionsCount)")
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(sessionsCount == 1 ? "Sessão" : "Sessões")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray.opacity(0.5))
                .padding(.leading, 8)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        ._onButtonGesture { pressing in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = pressing
            }
        } perform: {}
    }
}
