import SwiftUI
import SwiftData

struct AddPatientView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var newName = ""
    @State private var newContact = ""
    @State private var newSessionValue: Double = 150.0
    
    @State private var isRecurring: Bool = false
    @State private var newSingleDate: Date = Date()
    @State private var newWeekdays: Set<Int> = [2] // 2 = Segunda por padrão
    @State private var newDefaultTime: Date = Date()
    @State private var syncToCalendar: Bool = true
    
    @State private var isAnimatingButton = false
    
    let weekdays = ["Dom", "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Gradient
                LinearGradient(colors: [Color.sageGreen.opacity(0.15), Color(.systemBackground)],
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        // Glass Card: Dados Pessoais
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Dados Pessoais")
                                .font(.headline)
                                .foregroundColor(.sageGreen)
                            
                            HStack {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.gray)
                                TextField("Nome do Paciente", text: $newName)
                                    .font(.system(size: 18, weight: .medium, design: .rounded))
                            }
                            .padding()
                            .background(Color(.systemBackground).opacity(0.6))
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                            
                            HStack {
                                Image(systemName: "phone.fill")
                                    .foregroundColor(.gray)
                                TextField("Celular (11) 99999-9999", text: $newContact)
                                    .keyboardType(.numberPad)
                                    .font(.system(size: 16, weight: .regular, design: .rounded))
                                    .onChange(of: newContact) { newValue in
                                        newContact = formatPhoneNumber(newValue)
                                    }
                            }
                            .padding()
                            .background(Color(.systemBackground).opacity(0.6))
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(24)
                        
                        // Glass Card: Sessão
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Detalhes da Consulta")
                                .font(.headline)
                                .foregroundColor(.sageGreen)
                            
                            HStack {
                                Text("Valor da Sessão")
                                    .fontWeight(.medium)
                                Spacer()
                                Text("R$")
                                    .foregroundColor(.secondary)
                                TextField("150.00", value: $newSessionValue, format: .currency(code: "BRL"))
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 80)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(Color(.systemBackground).opacity(0.8))
                                    .cornerRadius(8)
                            }
                            
                            Divider()
                            
                            Toggle("Gerar Sessões Recorrentes", isOn: $isRecurring.animation(.spring()))
                                .tint(.sageGreen)
                                .fontWeight(.medium)
                            
                            if isRecurring {
                                Text("Dias da Semana (Múltipla Seleção)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                HStack(spacing: 8) {
                                    ForEach(0..<7) { index in
                                        let dayIndex = index + 1
                                        let isSelected = newWeekdays.contains(dayIndex)
                                        
                                        Button(action: {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                                if isSelected && newWeekdays.count > 1 {
                                                    newWeekdays.remove(dayIndex)
                                                } else {
                                                    newWeekdays.insert(dayIndex)
                                                }
                                            }
                                        }) {
                                            Text(weekdays[index])
                                                .font(.system(size: 14, weight: isSelected ? .bold : .medium))
                                                .frame(width: 40, height: 40)
                                                .background(isSelected ? Color.sageGreen : Color(.systemBackground).opacity(0.6))
                                                .foregroundColor(isSelected ? .white : .primary)
                                                .clipShape(Circle())
                                                .shadow(color: isSelected ? Color.sageGreen.opacity(0.4) : .black.opacity(0.05), radius: 4, y: 2)
                                        }
                                    }
                                }
                                
                                Divider()
                                
                                DatePicker("Horário Padrão", selection: $newDefaultTime, displayedComponents: .hourAndMinute)
                                    .fontWeight(.medium)
                                    .tint(.sageGreen)
                            } else {
                                Text("Data e Hora da Consulta Única")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                DatePicker("Calendário", selection: $newSingleDate, displayedComponents: [.date, .hourAndMinute])
                                    .datePickerStyle(.graphical)
                                    .tint(.sageGreen)
                                    .background(Color(.systemBackground).opacity(0.5))
                                    .cornerRadius(12)
                            }
                            
                            Toggle("Sincronizar no Meu Calendário", isOn: $syncToCalendar)
                                .tint(.sageGreen)
                                .font(.subheadline)
                                .padding(.top, 4)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(24)
                        
                        Spacer()
                    }
                    .padding()
                }
            }
            .navigationTitle("Novo Paciente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: savePatientAndSessions) {
                        Text("Salvar")
                            .fontWeight(.bold)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(newName.isEmpty ? Color.gray.opacity(0.3) : Color.sageGreen)
                            .foregroundColor(newName.isEmpty ? .gray : .white)
                            .clipShape(Capsule())
                            .scaleEffect(isAnimatingButton ? 0.95 : 1.0)
                    }
                    .disabled(newName.isEmpty)
                }
            }
        }
    }
    
    private func savePatientAndSessions() {
        withAnimation(.spring()) {
            isAnimatingButton = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            isAnimatingButton = false
            let viewModel = MainViewModel(modelContext: modelContext)
            
            // Adiciona o paciente (Usamos o primeiro valor de `newWeekdays` como backup para defaultWeekday)
            viewModel.addPatient(
                name: newName,
                contact: newContact,
                sessionValue: newSessionValue,
                defaultWeekday: newWeekdays.first ?? 2,
                defaultTime: newDefaultTime
            )
            
            if isRecurring {
                if let addedPatient = try? modelContext.fetch(FetchDescriptor<Patient>()).first(where: { $0.name == newName }) {
                    viewModel.generateRecurringSessions(
                        patient: addedPatient,
                        startMonth: Date(),
                        selectedWeekdays: newWeekdays,
                        defaultTime: newDefaultTime,
                        syncToCalendar: syncToCalendar
                    )
                }
            } else {
                if let addedPatient = try? modelContext.fetch(FetchDescriptor<Patient>()).first(where: { $0.name == newName }) {
                    viewModel.addSession(to: addedPatient, date: newSingleDate, template: nil, syncToCalendar: syncToCalendar)
                }
            }
            
            dismiss()
        }
    }
    
    private func formatPhoneNumber(_ number: String) -> String {
        let cleanNumber = number.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let mask = "(XX) XXXXX-XXXX"
        var result = ""
        var index = cleanNumber.startIndex
        
        for ch in mask where index < cleanNumber.endIndex {
            if ch == "X" {
                result.append(cleanNumber[index])
                index = cleanNumber.index(after: index)
            } else {
                result.append(ch)
            }
        }
        return result
    }
}
