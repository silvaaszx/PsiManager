import SwiftUI
import SwiftData

struct PatientDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var patient: Patient
    @Query(sort: \AnamnesisTemplate.title) private var templates: [AnamnesisTemplate]
    
    @State private var showingAddSession = false
    @State private var newSessionDate = Date()
    @State private var newSessionTemplate: AnamnesisTemplate? = nil
    @State private var addToCalendar = false
    
    @State private var searchText = ""
    @State private var generatedPDFURL: URL? = nil
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Parallax / Sticky Header Simples
                GeometryReader { geometry in
                    let offset = geometry.frame(in: .global).minY
                    let isScrolled = offset < 0
                    let headerHeight = isScrolled ? max(100, 250 + offset) : 250 + offset
                    
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(colors: [.sageGreen, .sageGreen.opacity(0.7)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(String(patient.name.prefix(1).uppercased()))
                                .font(.system(size: 60, weight: .bold))
                                .foregroundColor(.white.opacity(0.3))
                                .offset(x: -10, y: 20)
                            
                            Text(patient.name)
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(patient.contact.isEmpty ? "Sem contato cadastrado" : patient.contact)
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding()
                        .padding(.bottom, 20)
                    }
                    .frame(height: headerHeight)
                    .offset(y: isScrolled ? -offset : 0)
                }
                .frame(height: 250)
                
                // Opções Financeiras e de Exportação
                VStack(spacing: 24) {
                    
                    HStack(spacing: 16) {
                        VStack(alignment: .leading) {
                            Text("Sessão")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(String(format: "R$ %.2f", patient.sessionValue))
                                .font(.title3)
                                .fontWeight(.bold)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
                        
                        Button(action: {
                            self.generatedPDFURL = PDFGeneratorService.generateMonthlyReport(for: patient)
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: "doc.text.fill")
                                    .font(.title2)
                                Text("Gerar Caixa")
                                    .font(.caption)
                                    .fontWeight(.bold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.8))
                            .cornerRadius(16)
                            .shadow(color: .blue.opacity(0.3), radius: 8, y: 4)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, -20)
                    .zIndex(1)
                    
                    if let pdfURL = generatedPDFURL {
                        ShareLink(item: pdfURL, subject: Text("Relatório - \(patient.name)"), message: Text("Segue o relatório emitido pelo PsiManager.")) {
                            Label("Compartilhar PDF Gerado", systemImage: "square.and.arrow.up")
                                .foregroundColor(.white)
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.sageGreen)
                                .cornerRadius(16)
                                .padding(.horizontal)
                                .shadow(color: .sageGreen.opacity(0.3), radius: 8, y: 4)
                        }
                    }
                    
                    // Sessões
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Sessões Anteriores")
                                .font(.title3)
                                .fontWeight(.bold)
                            Spacer()
                            Button(action: { showingAddSession = true }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.sageGreen)
                            }
                        }
                        .padding(.horizontal)
                        
                        let filteredSessions = getFilteredSessions()
                        if filteredSessions.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "note.text")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray.opacity(0.5))
                                Text("Nenhuma sessão registrada.")
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredSessions) { session in
                                    NavigationLink(destination: SessionDetailView(session: session)) {
                                        SessionCard(session: session)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .edgesIgnoringSafeArea(.top)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        withAnimation {
                            patient.isActive.toggle()
                        }
                    }) {
                        if patient.isActive {
                            Label("Arquivar (Ocultar da Home)", systemImage: "archivebox")
                        } else {
                            Label("Desarquivar Paciente", systemImage: "archivebox.fill")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .shadow(radius: 2)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Buscar em tags ou relatos...")
        .sheet(isPresented: $showingAddSession) {
            NavigationStack {
                Form {
                    Section {
                        DatePicker("Data e Hora", selection: $newSessionDate)
                    }
                    Section(header: Text("Integração")) {
                        Toggle("Adicionar ao Calendário do iPhone", isOn: $addToCalendar)
                            .tint(.sageGreen)
                    }
                    Section(header: Text("Modelo de Prontuário")) {
                        if templates.isEmpty {
                            Text("Nenhum modelo criado em Ajustes.")
                                .foregroundColor(.secondary)
                                .font(.footnote)
                        } else {
                            Picker("Selecionar Modelo", selection: $newSessionTemplate) {
                                Text("Nenhum").tag(nil as AnamnesisTemplate?)
                                ForEach(templates) { template in
                                    Text(template.title).tag(template as AnamnesisTemplate?)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                    }
                }
                .navigationTitle("Agendar Sessão")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancelar") { showingAddSession = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Salvar") {
                            let viewModel = MainViewModel(modelContext: modelContext)
                            viewModel.addSession(to: patient, date: newSessionDate, template: newSessionTemplate, syncToCalendar: addToCalendar)
                            showingAddSession = false
                        }
                    }
                }
            }
        }
    }
    
    private func getFilteredSessions() -> [Session] {
        let sorted = patient.sessions?.sorted(by: { $0.date > $1.date }) ?? []
        if searchText.isEmpty { return sorted }
        return sorted.filter {
            $0.clinicalNotes.localizedCaseInsensitiveContains(searchText) ||
            $0.tags.contains { t in t.localizedCaseInsensitiveContains(searchText) }
        }
    }
}

struct SessionCard: View {
    let session: Session
    var body: some View {
        HStack(spacing: 16) {
            VStack {
                Text(session.date, style: .date)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.sageGreen)
                Text(session.date, style: .time)
                    .font(.title3)
                    .fontWeight(.heavy)
            }
            .frame(width: 60)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 6) {
                // Exibe as tags se existirem
                if !session.tags.isEmpty {
                    HStack {
                        ForEach(session.tags.prefix(2), id: \.self) { tag in
                            Text(tag)
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.sageGreen.opacity(0.15))
                                .cornerRadius(8)
                                .foregroundColor(.sageGreen)
                        }
                    }
                } else {
                    Text("Sem Tags")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Text(session.isPaid ? "Pagamento Realizado" : "Pagamento Pendente")
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(session.isPaid ? .green : .orange)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray.opacity(0.4))
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
    }
}
