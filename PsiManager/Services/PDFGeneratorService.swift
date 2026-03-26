import Foundation
import PDFKit
import SwiftUI

final class PDFGeneratorService {
    
    static func generateMonthlyReport(for patient: Patient) -> URL? {
        // Criar formato de dados básico (A4 Size)
        let format = UIGraphicsPDFRendererFormat()
        let pageWidth = 8.5 * 72.0 // 8.5 inches * 72 points per inch
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            // Desenhar texto no PDF
            let title = "Relatório de Sessões - PsiManager"
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24)
            ]
            title.draw(at: CGPoint(x: 50, y: 50), withAttributes: titleAttributes)
            
            let subtitle = "Paciente: \(patient.name)"
            let subtitleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 18)
            ]
            subtitle.draw(at: CGPoint(x: 50, y: 90), withAttributes: subtitleAttributes)
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            dateFormatter.locale = Locale(identifier: "pt_BR")
            
            var currentY: CGFloat = 140
            
            let sessions = patient.sessions?.sorted { $0.date > $1.date } ?? []
            
            var totalPaid: Double = 0
            var totalPending: Double = 0
            
            for session in sessions {
                let statusText = session.isPaid ? "Paga" : "Pendente"
                let line = "Data: \(dateFormatter.string(from: session.date)) - Status: \(statusText)"
                line.draw(at: CGPoint(x: 50, y: currentY), withAttributes: [.font: UIFont.systemFont(ofSize: 14)])
                currentY += 25
                
                if session.isPaid {
                    totalPaid += patient.sessionValue
                } else {
                    totalPending += patient.sessionValue
                }
            }
            
            currentY += 20
            "Total Pago: R$ \(String(format: "%.2f", totalPaid))".draw(at: CGPoint(x: 50, y: currentY), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 14)])
            currentY += 20
            "Total Pendente: R$ \(String(format: "%.2f", totalPending))".draw(at: CGPoint(x: 50, y: currentY), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 14)])
        }
        
        // Salvar temp file
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = "Relatorio_\(patient.name.replacingOccurrences(of: " ", with: "_")).pdf"
        let fileURL = tempDir.appendingPathComponent(fileName)
        
        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("Erro ao gerar PDF: \(error.localizedDescription)")
            return nil
        }
    }
    
    static func generateSessionSOAPReport(for session: Session, psychName: String) -> URL? {
        // Formato A4
        let format = UIGraphicsPDFRendererFormat()
        let pageWidth = 8.5 * 72.0
        let pageHeight = 11 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            // Cabeçalho
            let title = "Laudo Clínico de Evolução - PsiManager"
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 20)
            ]
            title.draw(at: CGPoint(x: 50, y: 50), withAttributes: titleAttributes)
            
            // Subcabeçalho
            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .long
            dateFormatter.locale = Locale(identifier: "pt_BR")
            
            guard let patient = session.patient else { return }
            
            let infoText = """
            Profissional Responsável: \(psychName)
            Paciente: \(patient.name)
            Data da Sessão: \(dateFormatter.string(from: session.date))
            """
            
            let infoAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14)
            ]
            
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.lineSpacing = 6
            let infoAttrString = NSAttributedString(string: infoText, attributes: [
                .font: UIFont.systemFont(ofSize: 14),
                .paragraphStyle: paragraphStyle
            ])
            
            infoAttrString.draw(at: CGPoint(x: 50, y: 90))
            
            // Divisor
            let dividerPath = UIBezierPath()
            dividerPath.move(to: CGPoint(x: 50, y: 155))
            dividerPath.addLine(to: CGPoint(x: pageWidth - 50, y: 155))
            dividerPath.lineWidth = 1
            UIColor.lightGray.setStroke()
            dividerPath.stroke()
            
            // Conteúdo (Notas)
            let notesHeader = "Evolução Clínica (Prontuário):"
            notesHeader.draw(at: CGPoint(x: 50, y: 175), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 16)])
            
            let textRect = CGRect(x: 50, y: 205, width: pageWidth - 100, height: pageHeight - 250)
            
            let notesAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13),
                .foregroundColor: UIColor.darkGray
            ]
            
            session.clinicalNotes.draw(in: textRect, withAttributes: notesAttributes)
        }
        
        // Salvar temp file
        let tempDir = FileManager.default.temporaryDirectory
        let safeDate = DateFormatter.localizedString(from: session.date, dateStyle: .short, timeStyle: .none).replacingOccurrences(of: "/", with: "-")
        let fileName = "Laudo_\(session.patient?.name.replacingOccurrences(of: " ", with: "_") ?? "Sessao")_\(safeDate).pdf"
        let fileURL = tempDir.appendingPathComponent(fileName)
        
        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("Erro ao gerar PDF do Laudo: \(error.localizedDescription)")
            return nil
        }
    }
}
