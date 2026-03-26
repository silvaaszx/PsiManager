import Foundation
import LocalAuthentication
import Observation

/// Gerenciador de autenticação biométrica (FaceID / TouchID).
/// Utilizamos Observation do iOS 17+ para manter o estado reativo nas Views.
@Observable
final class BiometricAuthManager {
    var isUnlocked: Bool = false
    var authError: String? = nil
    
    // Verifica se o dispositivo suporta biometria e tenta autenticar
    func authenticate() {
        let context = LAContext()
        var error: NSError?
        
        // Verifica se a autenticação biométrica está disponível (ou senha do dispositivo em fallback)
        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            let reason = "Autentique-se para acessar os prontuários dos pacientes."
            
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { success, authenticationError in
                DispatchQueue.main.async {
                    if success {
                        self.isUnlocked = true
                        self.authError = nil
                    } else {
                        self.isUnlocked = false
                        self.authError = authenticationError?.localizedDescription ?? "Falha na autenticação"
                    }
                }
            }
        } else {
            // Nem biometria nem senha configurada
            DispatchQueue.main.async {
                self.isUnlocked = false
                self.authError = "Segurança não configurada no dispositivo: \(error?.localizedDescription ?? "Desconhecido")"
            }
        }
    }
    
    func lock() {
        self.isUnlocked = false
    }
}
