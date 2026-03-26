import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var templates: [AnamnesisTemplate]
    
    @AppStorage("requireBiometrics") private var requireBiometrics: Bool = true
    @AppStorage("psychologistName") private var psychName: String = "Dr(a). Fulano"
    
    @State private var showingAddTemplate = false
    @State private var newTemplateTitle = ""
    @State private var newTemplateContent = ""
    @State private var showDocumentPicker = false
    
    @State private var isShowingEraseAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                // Perfil Section
                Section {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.sageGreen.opacity(0.2))
                                .frame(width: 65, height: 65)
                            
                            Text(String(psychName.prefix(1).uppercased()))
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.sageGreen)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            TextField("Seu Nome", text: $psychName)
                                .font(.title3)
                                .fontWeight(.medium)
                            
                            Text(psychName.lowercased().contains("dra") || psychName.lowercased().contains("psicóloga") ? "Psicóloga Clínica" : "Psicólogo Clínico")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Perfil")
                }
                
                // Segurança
                Section {
                    Toggle(isOn: $requireBiometrics) {
                        Label("Exigir FaceID / TouchID", systemImage: "faceid")
                            .foregroundColor(.sageGreen)
                    }
                    .tint(.sageGreen)
                } header: {
                    Text("Segurança")
                } footer: {
                    Text("Ao ativar, o PsiManager exibirá uma tela de cofre (LoginView) sempre que for aberto, protegendo os prontuários dos pacientes.")
                }
                
                // Anamneses
                Section {
                    NavigationLink(destination: TemplatesListView(templates: templates, onAdd: { showingAddTemplate = true }, onDelete: deleteTemplate)) {
                        Label("Modelos de Prontuário", systemImage: "text.document")
                            .foregroundColor(.primary)
                    }
                } header: {
                    Text("Produtividade")
                }
                
                // Zona de Perigo
                Section {
                    Button(role: .destructive, action: { isShowingEraseAlert = true }) {
                        Label("Apagar Todos os Dados", systemImage: "trash.fill")
                    }
                    .alert("Tem certeza Absoluta?", isPresented: $isShowingEraseAlert) {
                        Button("Cancelar", role: .cancel) { }
                        Button("Sim, Apagar Tudo", role: .destructive) {
                            eraseAllData()
                        }
                    } message: {
                        Text("Isso vai apagar permanentemente todos os seus Pacientes, Sessões e Prontuários (pois são salvos apenas localmente).")
                    }
                } header: {
                    Text("Zona de Perigo")
                } footer: {
                    Text("PsiManager V1.0 • Seguro e Offline")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 20)
                }
            }
            .navigationTitle("Ajustes")
            .sheet(isPresented: $showingAddTemplate) {
                NavigationStack {
                    ZStack {
                        LinearGradient(colors: [Color.sageGreen.opacity(0.15), Color(.systemBackground)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                            .ignoresSafeArea()
                        
                        ScrollView {
                            VStack(spacing: 24) {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Título do Modelo")
                                        .font(.headline)
                                        .foregroundColor(.sageGreen)
                                    TextField("Ex: TCC, Avaliação Inicial...", text: $newTemplateTitle)
                                        .font(.system(size: 18, weight: .medium))
                                        .padding()
                                        .background(Color(.systemBackground).opacity(0.8))
                                        .cornerRadius(12)
                                }
                                .padding()
                                .background(.ultraThinMaterial)
                                .cornerRadius(24)
                                
                                VStack(alignment: .leading, spacing: 16) {
                                    HStack {
                                        Text("Estrutura (Tópicos base)")
                                            .font(.headline)
                                            .foregroundColor(.sageGreen)
                                        Spacer()
                                        Button(action: { showDocumentPicker = true }) {
                                            Label("Tirar de um PDF", systemImage: "doc.arrow.down")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                                .padding(8)
                                                .background(Color.sageGreen.opacity(0.1))
                                                .foregroundColor(.sageGreen)
                                                .cornerRadius(8)
                                        }
                                    }
                                    
                                    TextEditor(text: $newTemplateContent)
                                        .frame(minHeight: 250)
                                        .padding(8)
                                        .background(Color(.systemBackground).opacity(0.8))
                                        .cornerRadius(12)
                                }
                                .padding()
                                .background(.ultraThinMaterial)
                                .cornerRadius(24)
                            }
                            .padding()
                        }
                    }
                    .navigationTitle("Novo Modelo")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancelar") { showingAddTemplate = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Salvar") {
                                let viewModel = MainViewModel(modelContext: modelContext)
                                viewModel.addTemplate(title: newTemplateTitle, content: newTemplateContent)
                                showingAddTemplate = false
                                newTemplateTitle = ""
                                newTemplateContent = ""
                            }
                            .fontWeight(.bold)
                            .disabled(newTemplateTitle.isEmpty)
                        }
                    }
                    .sheet(isPresented: $showDocumentPicker) {
                        DocumentPicker(fileText: $newTemplateContent)
                    }
                }
            }
        }
    }
    
    private func deleteTemplate(at offsets: IndexSet) {
        let viewModel = MainViewModel(modelContext: modelContext)
        for index in offsets {
            let template = templates[index]
            viewModel.deleteTemplate(template)
        }
    }
    
    private func eraseAllData() {
        // Apaga do swiftData usando do-catch com try? context.delete(model: Patient.self)
        do {
            try modelContext.delete(model: Patient.self)
            try modelContext.delete(model: Session.self)
            try modelContext.delete(model: AnamnesisTemplate.self)
            try modelContext.save()
        } catch {
            print("Failed to erase all data")
        }
    }
}

// Sub-tela dedicada aos Templates para organizar melhor as Configurações
struct TemplatesListView: View {
    var templates: [AnamnesisTemplate]
    var onAdd: () -> Void
    var onDelete: (IndexSet) -> Void
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            
            VStack {
                if templates.isEmpty {
                    Spacer()
                    Image(systemName: "text.document.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.sageGreen.opacity(0.5))
                    Text("Nenhum modelo criado.")
                        .font(.headline)
                        .padding(.top)
                    Text("Crie modelos (como TCC, Psicanálise) para estruturar seus prontuários diários.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    Spacer()
                } else {
                    List {
                        Section(footer: Text("Esses modelos ficarão disponíveis rápido ao agendar uma sessão nova pela tela do Paciente.")) {
                            ForEach(templates) { template in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(template.title)
                                        .font(.headline)
                                        .foregroundColor(.sageGreen)
                                    Text(template.contentTemplate)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(3)
                                }
                                .padding(.vertical, 8)
                            }
                            .onDelete(perform: onDelete)
                        }
                    }
                }
            }
        }
        .navigationTitle("Seus Modelos")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: onAdd) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.sageGreen)
                }
            }
        }
    }
}
