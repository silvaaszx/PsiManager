import SwiftUI

struct SplashView: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            Color.sageGreen.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Mock Logo / Icone
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.2))
                        .frame(width: 140, height: 140)
                    
                    Image(systemName: "brain.head.profile")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 70, height: 70)
                        .foregroundColor(.white)
                }
                .scaleEffect(isAnimating ? 1.05 : 0.95)
                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)
                
                Text("PsiManager")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 10)
                    .animation(.easeOut(duration: 1.0).delay(0.2), value: isAnimating)
                
                Text("Seu consultório, seguro e local.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .opacity(isAnimating ? 1 : 0)
                    .animation(.easeOut(duration: 1.0).delay(0.5), value: isAnimating)
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
}
