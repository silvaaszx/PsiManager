import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @AppStorage("psychologistName") private var psychName: String = ""
    @State private var currentPage = 0
    @FocusState private var isNameFocused: Bool
    
    var onComplete: () -> Void
    
    var body: some View {
        ZStack {
            Color.sageGreen.opacity(0.1).ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                // Página 1: Boas-vindas
                VStack(spacing: 24) {
                    Spacer()
                    Image(systemName: "brain.head.profile")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .foregroundColor(.sageGreen)
                    
                    Text("Bem-vindo ao\nPsiManager")
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                        .multilineTextAlignment(.center)
                    
                    Text("Deixe a inteligência artificial transformar\nsuas anotações soltas em prontuários perfeitos.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                    Spacer()
                }
                .tag(0)
                
                // Página 2: Privacidade e Segurança
                VStack(spacing: 24) {
                    Spacer()
                    Image(systemName: "lock.shield.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .foregroundColor(.sageGreen)
                    
                    Text("100% Offline e Focado em Privacidade")
                        .font(.title)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    Text("Seus pacientes e sessões ficam armazenados unicamente no seu dispositivo sob forte criptografia nativa e Face ID.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                    Spacer()
                }
                .tag(1)
                
                // Página 3: Nome do Profissional
                VStack(spacing: 24) {
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(Color.sageGreen.opacity(0.2))
                            .frame(width: 100, height: 100)
                        Image(systemName: "signature")
                            .font(.system(size: 40))
                            .foregroundColor(.sageGreen)
                    }
                    
                    Text("Como seus pacientes lhe chamam?")
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    TextField("Ex: Dra. Ana Silva", text: $psychName)
                        .focused($isNameFocused)
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 5)
                        .padding(.horizontal, 40)
                        .multilineTextAlignment(.center)
                    
                    Spacer()
                }
                .tag(2)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
            .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
            
            // Controle de Botões
            VStack {
                Spacer()
                
                Button(action: nextStep) {
                    Text(currentPage == 2 ? "Começar Agora" : "Continuar")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            (currentPage == 2 && psychName.trimmingCharacters(in: .whitespaces).isEmpty)
                            ? Color.gray
                            : Color.sageGreen
                        )
                        .cornerRadius(16)
                        .shadow(color: .sageGreen.opacity(0.3), radius: 10, y: 5)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
                .disabled(currentPage == 2 && psychName.trimmingCharacters(in: .whitespaces).isEmpty)
                .animation(.easeInOut, value: currentPage)
                .animation(.easeInOut, value: psychName)
            }
        }
        .onAppear {
            if psychName.isEmpty {
                psychName = "Dr(a). "
            }
        }
        .onChange(of: currentPage) { newValue in
            if newValue == 2 {
                isNameFocused = true
            } else {
                isNameFocused = false
            }
        }
    }
    
    private func nextStep() {
        if currentPage < 2 {
            withAnimation {
                currentPage += 1
            }
        } else {
            hasCompletedOnboarding = true
            onComplete()
        }
    }
}
