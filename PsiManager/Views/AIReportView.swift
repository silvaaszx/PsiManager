import SwiftUI
import SwiftData

struct AIReportView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var templates: [AnamnesisTemplate]
    
    @Bindable var session: Session
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedTemplate: AnamnesisTemplate? = nil
    
    @State private var rawText = ""
    @State private var isGenerating = false
    @State private var hasGenerated = false
    @State private var errorMessage: String? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        Text("Laudo Assistido")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .padding(.top)
                        
                        Text("Dite ou escreva de forma solta o que ocorreu na sessão. Nossa IA (local) formatará tudo de forma estruturada para o seu prontuário.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        // Área de notas brutas
                        VStack(alignment: .leading) {
                            Text("Anotações Brutas")
                                .font(.headline)
                                .foregroundColor(.sageGreen)
                            
                            TextEditor(text: $rawText)
                                .frame(height: 150)
                                .padding()
                                .background(Color(.systemBackground))
                                .cornerRadius(16)
                                .shadow(color: .black.opacity(0.04), radius: 5, y: 2)
                            
                            // App Store Guideline 5.1.1 Compliance (Privacy Disclaimer)
                            HStack(alignment: .top) {
                                Image(systemName: "hand.raised.fill")
                                    .foregroundColor(.orange)
                                Text("Privacidade (Apple Guideline 5.1.1): Os dados de texto desta tela são enviados e processados de forma anônima pela API do Google Gemini. Nenhuma informação pessoal ou de identificação do paciente deve ser digitada aqui.")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 4)
                        }
                        .padding(.horizontal)
                        
                        if let error = errorMessage {
                            Text("Erro: \(error)")
                                .foregroundColor(.red)
                                .font(.footnote)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                        }
                        
                        if isGenerating {
                            ProgressView("Estruturando Prontuário...")
                                .padding()
                        } else if hasGenerated {
                            VStack(alignment: .leading) {
                                Text("Resultado Profissional")
                                    .font(.headline)
                                    .foregroundColor(.sageGreen)
                                
                                ScrollView {
                                    Text(session.clinicalNotes)
                                        .padding()
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .frame(height: 200)
                                .background(Color(.systemBackground))
                                .cornerRadius(16)
                                .shadow(color: .black.opacity(0.04), radius: 5, y: 2)
                            }
                            .padding(.horizontal)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        
                        
                        if !templates.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Estrutura (Opcional)")
                                    .font(.headline)
                                    .foregroundColor(.sageGreen)
                                
                                Picker("Escolher Modelo", selection: $selectedTemplate) {
                                    Text("Nenhum (Padrão Clínico SOAP)").tag(AnamnesisTemplate?.none)
                                    ForEach(templates) { template in
                                        Text(template.title).tag(AnamnesisTemplate?.some(template))
                                    }
                                }
                                .pickerStyle(.menu)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                        }
                        
                        Spacer(minLength: 40)
                    }
                }
                
                VStack {
                    Spacer()
                    Button(action: generateReport) {
                        HStack {
                            Image(systemName: hasGenerated ? "checkmark.circle.fill" : "wand.and.stars")
                            Text(hasGenerated ? "Finalizar" : "Gerar Laudo Profissional")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(rawText.isEmpty ? Color.gray.opacity(0.5) : Color.sageGreen)
                        .cornerRadius(16)
                        .shadow(color: rawText.isEmpty ? .clear : .sageGreen.opacity(0.4), radius: 10, y: 5)
                            
                    }
                    .disabled(rawText.isEmpty || isGenerating)
                    .padding()
                }
            }
            .navigationBarItems(trailing: Button("Fechar") { dismiss() })
            .onAppear {
                // Se já houver algo no clinicalNotes da sessão mas quisermos reformular
                if !session.clinicalNotes.isEmpty && !hasGenerated {
                    rawText = session.clinicalNotes
                }
                
                // Tenta pré-selecionar o primeiro template se houver e a nota estiver vazia (para facilitar)
                if rawText.isEmpty, let firstTemplate = templates.first {
                    selectedTemplate = firstTemplate
                }
            }
        }
    }
    
    private func generateReport() {
        if hasGenerated {
            dismiss()
            return
        }
        
        withAnimation {
            isGenerating = true
            errorMessage = nil
        }
        
        // Chamada real ao Gemini AI Studio
        Task {
            do {
                let templateContent = selectedTemplate?.contentTemplate
                let formattedText = try await GeminiService.shared.generateSOAPReport(from: rawText, customStructure: templateContent)
                
                await MainActor.run {
                    withAnimation {
                        isGenerating = false
                        session.clinicalNotes = formattedText
                        hasGenerated = true
                    }
                }
            } catch {
                await MainActor.run {
                    withAnimation {
                        isGenerating = false
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
}
