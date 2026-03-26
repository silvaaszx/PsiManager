import SwiftUI

enum AppState {
    case splash
    case onboarding
    case lockScreen
    case content
}

struct RootView: View {
    @State private var appState: AppState = .splash
    @AppStorage("requireBiometrics") private var requireBiometrics = true
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    
    var body: some View {
        Group {
            switch appState {
            case .splash:
                SplashView()
                    .onAppear {
                        // Simula tempo de loading/carregamento do SwiftData/Inicialização
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                if !hasCompletedOnboarding {
                                    appState = .onboarding
                                } else if requireBiometrics {
                                    appState = .lockScreen
                                } else {
                                    appState = .content
                                }
                            }
                        }
                    }
            case .onboarding:
                OnboardingView {
                    withAnimation(.easeInOut) {
                        if requireBiometrics {
                            appState = .lockScreen
                        } else {
                            appState = .content
                        }
                    }
                }
                .transition(.opacity.combined(with: .slide))
            case .lockScreen:
                LoginView {
                    withAnimation(.easeInOut) {
                        appState = .content
                    }
                }
            case .content:
                ContentView()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
    }
}

struct LoginView: View {
    var onUnlock: () -> Void
    @State private var isAuthenticating = false
    @State private var authError = false
    @State private var authManager = BiometricAuthManager()
    
    var body: some View {
        ZStack {
            // Fundo escurecido premium
            LinearGradient(colors: [Color(.systemBackground), Color.sageGreen.opacity(0.2)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Ícone Cadeado
                ZStack {
                    Circle()
                        .fill(authError ? Color.red.opacity(0.1) : Color.sageGreen.opacity(0.1))
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: authError ? "lock.open.trianglebadge.exclamationmark.fill" : "lock.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 50, height: 50)
                        .foregroundColor(authError ? .red : .sageGreen)
                }
                
                VStack(spacing: 12) {
                    Text("Cofre Fechado")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("O PsiManager foi bloqueado para proteger os prontuários e dados financeiros dos seus pacientes.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                Spacer()
                
                Button(action: authenticate) {
                    HStack {
                        Image(systemName: "faceid")
                            .font(.title2)
                        Text("Desbloquear")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.sageGreen)
                    .cornerRadius(16)
                    .shadow(color: .sageGreen.opacity(0.4), radius: 10, y: 5)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .onChange(of: authManager.isUnlocked) { newValue in
            if newValue {
                isAuthenticating = false
                onUnlock()
            }
        }
        .onChange(of: authManager.authError) { newValue in
            isAuthenticating = false
            withAnimation {
                authError = newValue != nil
            }
        }
        .onAppear {
            authenticate()
        }
    }
    
    private func authenticate() {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        authError = false
        
        // Trigger authentication; results will be observed via onChange modifiers
        authManager.authenticate()
    }
}
