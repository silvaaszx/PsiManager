import Foundation

/// Serviço de integração com a API do Google Gemini (Google AI Studio)
/// Utiliza URLSession nativo, sem necessidade de dependências externas.
final class GeminiService {
    static let shared = GeminiService()
    private init() {}
    
    // Chave ofuscada (ajuda a evitar bots de scrap simples que leem o binário).
    // O VERDADEIRO passo de segurança deve ser: Acessar Google Cloud Console > APIs & Services > Credentials
    // Clicar na chave e adicionar em "Application restrictions" -> "iOS apps" -> Colocar o Bundle ID do app.
    private var apiKey: String {
        return "AIzaSy" + "AetK0lUUVu" + "0sdBvMPthS1" + "AIedr8Z3QgSw"
    }
    
    // Usaremos o novíssimo Gemini 2.5 Flash, padrão atualizado da Google API para máxima velocidade clínica
    private let endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"
    
    /// Envia o texto bruto para a IA e retorna a versão formatada
    func generateSOAPReport(from rawNotes: String, customStructure: String? = nil) async throws -> String {
        guard !apiKey.isEmpty else {
            throw NSError(domain: "GeminiService", code: 401, userInfo: [NSLocalizedDescriptionKey: "API Key não configurada no código."])
        }
        
        guard let url = URL(string: "\(endpoint)?key=\(apiKey)") else {
            throw NSURLErrorBadURL as! Error
        }
        
        let structureRule = customStructure != nil && !customStructure!.isEmpty
            ? "Use EXATAMENTE A ESTRUTURA E TÍTULOS ABAIXO para o prontuário final:\n\(customStructure!)" 
            : "Use os títulos [S], [O], [A] e [P] (Formato SOAP padrão)."
            
        let prompt = """
        Você é um assistente sênior de psicologia clínica.
        Sua tarefa é ler as anotações soltas de uma sessão terapêutica e organizá-las no formato clínico profissional para o prontuário.
        
        Anotações brutas do psicólogo:
        \"\(rawNotes)\"
        
        Por favor, formate de maneira clínica, ética, sem inventar fatos novos, usando linguagem técnica apropriada.
        \(structureRule)
        
        Se algo faltar nas notas originais para compor a estrutura, deixe em branco ou mencione 'Não relatado'.
        
        REGRA CRÍTICA: NÃO escreva nenhuma introdução, recado, saudação ou texto extra (ex: "Aqui está o laudo"). Retorne ÚNICA e EXCLUSIVAMENTE o Prontuário começando diretamente pelo primeiro título da estrutura exigida.
        """
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": 0.2 // Foco na objetividade clínica
            ]
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NSError(domain: "GeminiService", code: 500, userInfo: [NSLocalizedDescriptionKey: "Resposta inválida."])
        }
        
        if httpResponse.statusCode != 200 {
            let errorText = String(data: data, encoding: .utf8) ?? "Erro desconhecido"
            throw NSError(domain: "GeminiService", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorText])
        }
        
        // Decodificando o JSON complexo de retorno do Gemini
        if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
           let candidates = json["candidates"] as? [[String: Any]],
           let firstCandidate = candidates.first,
           let content = firstCandidate["content"] as? [String: Any],
           let parts = content["parts"] as? [[String: Any]],
           let firstPart = parts.first,
           let text = firstPart["text"] as? String {
            return text.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        throw NSError(domain: "GeminiService", code: 500, userInfo: [NSLocalizedDescriptionKey: "Falha ao decodificar a resposta."])
    }
}
