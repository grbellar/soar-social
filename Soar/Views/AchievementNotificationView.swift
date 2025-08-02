import SwiftUI

struct AchievementNotificationView: View {
    let achievement: Achievement
    @State private var isVisible = false
    @State private var confettiVisible = false
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            // Background blur
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissNotification()
                }
            
            // Notification card
            VStack(spacing: 20) {
                // Achievement icon with animation
                ZStack {
                    Circle()
                        .fill(.blue)
                        .frame(width: 100, height: 100)
                        .scaleEffect(isVisible ? 1.0 : 0.3)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7), value: isVisible)
                    
                    Image(systemName: achievement.type.iconName)
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                        .scaleEffect(isVisible ? 1.0 : 0.3)
                        .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1), value: isVisible)
                    
                    // Golden ring for special effect
                    Circle()
                        .stroke(Color.yellow, lineWidth: 4)
                        .frame(width: 110, height: 110)
                        .scaleEffect(isVisible ? 1.0 : 0.3)
                        .opacity(isVisible ? 1.0 : 0.0)
                        .animation(.spring(response: 0.7, dampingFraction: 0.5).delay(0.2), value: isVisible)
                }
                
                // Achievement details
                VStack(spacing: 8) {
                    Text("🎉 Achievement Unlocked!")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                        .opacity(isVisible ? 1.0 : 0.0)
                        .offset(y: isVisible ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.3), value: isVisible)
                    
                    Text(achievement.type.title)
                        .font(.title2)
                        .fontWeight(.heavy)
                        .multilineTextAlignment(.center)
                        .opacity(isVisible ? 1.0 : 0.0)
                        .offset(y: isVisible ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.4), value: isVisible)
                    
                    Text(achievement.type.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .opacity(isVisible ? 1.0 : 0.0)
                        .offset(y: isVisible ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.5), value: isVisible)
                }
                
                // Dismiss button
                Button("Continue") {
                    dismissNotification()
                }
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .background(.blue)
                .cornerRadius(25)
                .opacity(isVisible ? 1.0 : 0.0)
                .offset(y: isVisible ? 0 : 20)
                .animation(.easeOut(duration: 0.5).delay(0.6), value: isVisible)
            }
            .padding(30)
            .background(Color(.systemBackground))
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
            .scaleEffect(isVisible ? 1.0 : 0.8)
            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isVisible)
            .padding(.horizontal, 40)
            
            // Confetti overlay
            if confettiVisible {
                ConfettiView()
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            withAnimation {
                isVisible = true
            }
            
            // Start confetti after a brief delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                confettiVisible = true
                
                // Stop confetti after 3 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    confettiVisible = false
                }
            }
        }
    }
    
    private func dismissNotification() {
        withAnimation(.easeIn(duration: 0.3)) {
            isVisible = false
            confettiVisible = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            onDismiss()
        }
    }
}

struct ConfettiView: View {
    @State private var confettiPieces: [ConfettiPiece] = []
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(confettiPieces, id: \.id) { piece in
                    Rectangle()
                        .fill(piece.color)
                        .frame(width: piece.size.width, height: piece.size.height)
                        .position(piece.position)
                        .rotationEffect(piece.rotation)
                        .opacity(piece.opacity)
                }
            }
            .onAppear {
                generateConfetti(in: geometry.size)
            }
        }
    }
    
    private func generateConfetti(in size: CGSize) {
        let colors: [Color] = [.blue, .green, .orange, .purple, .red, .yellow, .pink]
        
        for _ in 0..<50 {
            let piece = ConfettiPiece(
                position: CGPoint(
                    x: CGFloat.random(in: 0...size.width),
                    y: -20
                ),
                color: colors.randomElement() ?? .blue,
                size: CGSize(
                    width: CGFloat.random(in: 4...8),
                    height: CGFloat.random(in: 4...8)
                ),
                rotation: Angle.degrees(Double.random(in: 0...360)),
                opacity: 1.0
            )
            confettiPieces.append(piece)
            
            // Animate each piece
            withAnimation(.easeOut(duration: Double.random(in: 2...4)).delay(Double.random(in: 0...1))) {
                if let index = confettiPieces.firstIndex(where: { $0.id == piece.id }) {
                    confettiPieces[index].position.y = size.height + 50
                    confettiPieces[index].position.x += CGFloat.random(in: -100...100)
                    confettiPieces[index].rotation = Angle.degrees(Double.random(in: 360...720))
                    confettiPieces[index].opacity = 0.0
                }
            }
        }
    }
}

struct ConfettiPiece {
    let id = UUID()
    var position: CGPoint
    let color: Color
    let size: CGSize
    var rotation: Angle
    var opacity: Double
}

// Achievement notification overlay modifier
struct AchievementNotificationModifier: ViewModifier {
    @ObservedObject var achievementManager = AchievementManager.shared
    
    func body(content: Content) -> some View {
        content
            .overlay(
                Group {
                    if let achievement = achievementManager.newlyUnlockedAchievements.first {
                        AchievementNotificationView(achievement: achievement) {
                            achievementManager.clearNewAchievements()
                        }
                        .transition(.asymmetric(
                            insertion: .scale.combined(with: .opacity),
                            removal: .opacity
                        ))
                    }
                }
                .animation(.spring(), value: achievementManager.newlyUnlockedAchievements.count)
            )
    }
}

extension View {
    func achievementNotifications() -> some View {
        self.modifier(AchievementNotificationModifier())
    }
}