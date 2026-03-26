import SwiftUI
import SwiftData

struct SessionDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var session: Session
    
    @State private var authManager = BiometricAuthManager()
    @State private var newTagText = ""
    @State private var generatedPDFURL: URL? = nil
    @State private var showDocumentPicker = false
    @AppStorage("psychologistName") private var psychName: String = ""
    
    var body: some View {
        VStack {
            if authManager.isUnlocked {
                Form {
                    Section(header: Text("Informações da Sessão")) {
                        DatePicker("Data", selection: $session.date)
                        Toggle("Sessão Paga", isOn: $session.isPaid)
                            .tint(.sageGreen)
                    }
                    
                    Section(header: Text("Tags de Categorização"), footer: Text("Digite a tag e toque no + ou Return do teclado para adicionar.")) {
                        VStack(alignment: .leading, spacing: 12) {
                            if !session.tags.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack {
                                        ForEach(session.tags, id: \.self) { tag in
                                            HStack(spacing: 4) {
                                                Text(tag)
                                                    .font(.subheadline)
                                                Button(action: {
                                                    let vm = MainViewModel(modelContext: modelContext)
                                                    vm.removeTag(tag, from: session)
                                                }) {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .foregroundColor(.gray)
                                                }
                                            }
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(Color.sageGreen.opacity(0.15))
                                            .cornerRadius(16)
                                        }
                                    }
                                }
                            }
                            
                            HStack {
                                TextField("Nova Tag (ex: Ansiedade)", text: $newTagText)
                                    .onSubmit { addTag() }
                                
                                Button(action: addTag) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(newTagText.isEmpty ? .gray : .sageGreen)
                                }
                                .disabled(newTagText.isEmpty)
                            }
                        }
                    }
                    
                    Section(header: Text("Prontuário Clínico")) {
                        Button(action: { showDocumentPicker = true }) {
                            Label("Extrair Texto de PDF", systemImage: "doc.text.magnifyingglass")
                                .foregroundColor(.sageGreen)
                        }
                        
                        TextEditor(text: $session.clinicalNotes)
                            .frame(minHeight: 250)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                        
                        NavigationLink(destination: AIReportView(session: session)) {
                            Label("Gerar Laudo Profissional (IA Ver 1.0)", systemImage: "sparkles")
                                .foregroundColor(.sageGreen)
                                .font(.headline)
                        }
                        
                        Button(action: {
                            self.generatedPDFURL = PDFGeneratorService.generateSessionSOAPReport(for: session, psychName: psychName)
                        }) {
                            Label("Exportar PDF do Laudo", systemImage: "doc.viewfinder")
                                .foregroundColor(.blue)
                        }
                        
                        if let pdfURL = generatedPDFURL {
                            ShareLink(item: pdfURL, subject: Text("Prontuário - \(session.patient?.name ?? "")"), message: Text("Segue o prontuário em PDF.")) {
                                Label("Compartilhar PDF Gerado", systemImage: "square.and.arrow.up")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.sageGreen)
                                    .cornerRadius(12)
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                        }
                    }
                }
            } else {
                VStack(spacing: 24) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.sageGreen)
                    
                    Text("Acesso Restrito")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Os prontuários clínicos são protegidos. Autentique-se para visualizar os detalhes desta sessão.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                    
                    if let error = authManager.authError {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .padding()
                    }
                    
                    Button(action: {
                        authManager.authenticate()
                    }) {
                        Text("Desbloquear com Biometria")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.sageGreen)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
        }
        .navigationTitle("Detalhes da Sessão")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showDocumentPicker) {
            DocumentPicker(fileText: $session.clinicalNotes)
        }
        .onAppear {
            authManager.authenticate()
        }
        .onDisappear {
            authManager.lock()
        }
    }
    
    private func addTag() {
        let trimmed = newTagText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            let vm = MainViewModel(modelContext: modelContext)
            // Forma da hashtag dinamicamente
            let finalTag = trimmed.hasPrefix("#") ? trimmed : "#\(trimmed)"
            vm.addTag(to: session, tag: finalTag)
            newTagText = ""
        }
    }
}
