
import SwiftUI

struct Riddle: Identifiable {
    let id: Int
    let question: String
    let answer: String
    let xpRequired: Int
    let label: String
}

struct RiddleGridView: View {
    @ObservedObject var viewModel: GameViewModel
    var onDismiss: () -> Void
    
    @State private var selectedRiddle: Riddle?
    @State private var riddleInput: String = ""
    @State private var showFeedback = false
    @State private var feedbackMsg = ""
    @State private var showBadgeAward = false
    
    // Riddles Data
    let riddles = [
        Riddle(id: 0, question: "I am the language that styles the web universe. What am I?", answer: "CSS", xpRequired: 0, label: "WEB"),
        Riddle(id: 1, question: "I am a data structure where the last item in is the first one out. What am I?", answer: "STACK", xpRequired: 50, label: "LOGIC"),
        Riddle(id: 2, question: "I am the integrated environment where you spend most of your coding hours. What am I?", answer: "IDE", xpRequired: 100, label: "TOOLS"),
        Riddle(id: 3, question: "I am the heart of the operating system, managing everything. What am I?", answer: "KERNEL", xpRequired: 150, label: "SYSTEM")
    ]
    
    var body: some View {
        ZStack {
            Color.cryptoDarkBlue.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Button(action: onDismiss) {
                        Image(systemName: "arrow.left")
                            .font(.title2)
                            .foregroundColor(.cryptoText)
                            .padding(10)
                            .background(Color.cryptoNavy)
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text("SECURE RIDDLES")
                        .font(.system(size: 18, weight: .black, design: .monospaced))
                        .foregroundColor(.cryptoGreen)
                    Spacer()
                    CoinView(amount: viewModel.playerStats.coins)
                        .scaleEffect(0.8)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                Text("Decrypt all 4 sectors to assemble the Master Badge.")
                    .font(.caption)
                    .foregroundColor(.cryptoSubtext)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Spacer()
                
                // Puzzle Grid (2x2 Container)
                VStack(spacing: 0) { // No spacing for seamless image
                    HStack(spacing: 0) {
                        PuzzlePieceView(
                            riddle: riddles[0],
                            quadrant: .topLeft,
                            isUnlocked: viewModel.playerStats.experience >= riddles[0].xpRequired,
                            isCompleted: viewModel.playerStats.completedRiddles.contains(riddles[0].id),
                            action: { handleRiddleTap(riddles[0]) }
                        )
                        PuzzlePieceView(
                            riddle: riddles[1],
                            quadrant: .topRight,
                            isUnlocked: viewModel.playerStats.experience >= riddles[1].xpRequired,
                            isCompleted: viewModel.playerStats.completedRiddles.contains(riddles[1].id),
                            action: { handleRiddleTap(riddles[1]) }
                        )
                    }
                    HStack(spacing: 0) {
                        PuzzlePieceView(
                            riddle: riddles[2],
                            quadrant: .bottomLeft,
                            isUnlocked: viewModel.playerStats.experience >= riddles[2].xpRequired,
                            isCompleted: viewModel.playerStats.completedRiddles.contains(riddles[2].id),
                            action: { handleRiddleTap(riddles[2]) }
                        )
                        PuzzlePieceView(
                            riddle: riddles[3],
                            quadrant: .bottomRight,
                            isUnlocked: viewModel.playerStats.experience >= riddles[3].xpRequired,
                            isCompleted: viewModel.playerStats.completedRiddles.contains(riddles[3].id),
                            action: { handleRiddleTap(riddles[3]) }
                        )
                    }
                }
                .padding(4)
                .background(Color.cryptoNavy.opacity(0.3))
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 5)
                
                Spacer()
                
                if viewModel.playerStats.hasDeveloperBadge {
                    Text("BADGE RECOVERED: MASTER DEVELOPER")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.cryptoGreen)
                        .padding()
                        .background(Color.cryptoNavy.opacity(0.8))
                        .cornerRadius(10)
                }
            }
            // Mystery Popup Overlay
            if let riddle = selectedRiddle {
                mysteryBoxOverlay(for: riddle)
            }
            
            // Completion Animation Overlay
            if showBadgeAward {
                badgeAwardOverlay
            }
        }
    }
    
    private func handleRiddleTap(_ riddle: Riddle) {
        if viewModel.playerStats.experience >= riddle.xpRequired {
            if !viewModel.playerStats.completedRiddles.contains(riddle.id) {
                withAnimation { selectedRiddle = riddle }
                riddleInput = ""
            }
        }
    }
    
    private func checkAnswer() {
        guard let riddle = selectedRiddle else { return }
        
        if riddleInput.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() == riddle.answer {
            feedbackMsg = "ACCESS GRANTED: PIECE UNLOCKED"
            showFeedback = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                // Update stats and close popup
                 withAnimation {
                    if !viewModel.playerStats.completedRiddles.contains(riddle.id) {
                        viewModel.playerStats.completedRiddles.append(riddle.id)
                        viewModel.playerStats.coins += 25
                        
                        // Check completion inside the same update cycle
                        if viewModel.playerStats.completedRiddles.count >= 4 && !viewModel.playerStats.hasDeveloperBadge {
                            viewModel.playerStats.hasDeveloperBadge = true
                            viewModel.playerStats.experience += 25
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                showBadgeAward = true
                            }
                        }
                        UserDefaultsManager.shared.saveStats(viewModel.playerStats)
                    }
                    selectedRiddle = nil
                    showFeedback = false
                }
            }
        } else {
            feedbackMsg = "ACCESS DENIED: INCORRECT"
            showFeedback = true
        }
    }
    
    private func mysteryBoxOverlay(for riddle: Riddle) -> some View {
        ZStack {
            Color.black.opacity(0.8).edgesIgnoringSafeArea(.all)
                .onTapGesture { selectedRiddle = nil }
            
            VStack(spacing: 25) {
                Text("MYSTERY BOX: \(riddle.label)")
                    .font(.system(size: 16, weight: .black, design: .monospaced))
                    .foregroundColor(.cryptoPurple)
                
                Image(systemName: "cube.box.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.cryptoGreen)
                    .padding()
                    .rotationEffect(.degrees(showFeedback ? 360 : 0))
                    .animation(showFeedback ? Animation.linear(duration: 1).repeatForever(autoreverses: false) : .default, value: showFeedback)
                
                Text(riddle.question)
                    .font(.headline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding()
                
                TextField("ANSWER", text: $riddleInput)
                    .font(.system(size: 20, weight: .black, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                    .foregroundColor(.white)
                    .accentColor(.cryptoGreen)
                    .autocapitalization(.allCharacters)
                    .disableAutocorrection(true)
                
                if showFeedback {
                    Text(feedbackMsg)
                        .font(.caption)
                        .foregroundColor(feedbackMsg.contains("CORRECT") ? .cryptoGreen : .cryptoError)
                        .bold()
                }
                
                Button(action: checkAnswer) {
                    Text("UNLOCK PIECE")
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.cryptoGreen)
                        .cornerRadius(12)
                }
            }
            .padding(30)
            .background(Color.cryptoNavy)
            .cornerRadius(25)
            .padding(40)
            .shadow(radius: 20)
            .overlay(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(Color.cryptoPurple, lineWidth: 2)
            )
        }
    }
    
    private var badgeAwardOverlay: some View {
        ZStack {
            Color.black.opacity(0.9).edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 30) {
                Text("SYSTEM INTEGRATION COMPLETE")
                    .font(.system(size: 18, weight: .black, design: .monospaced))
                    .foregroundColor(.cryptoGreen)
                
                DeveloperBadgeView()
                    .scaleEffect(showBadgeAward ? 1.0 : 0.5)
                    .opacity(showBadgeAward ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6), value: showBadgeAward)
                
                VStack(spacing: 5) {
                    Text("BADGE ACQUIRED")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.cryptoSubtext)
                    Text("MASTER DEVELOPER")
                        .font(.system(size: 24, weight: .black, design: .monospaced))
                        .foregroundColor(.cryptoText)
                        .multilineTextAlignment(.center)
                }
                
                Button("CONFIRM") {
                    withAnimation {
                        showBadgeAward = false
                    }
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 15)
                .background(Color.cryptoGreen)
                .foregroundColor(.black)
                .cornerRadius(15)
            }
        }
    }
}

enum Quadrant {
    case topLeft, topRight, bottomLeft, bottomRight
}

struct PuzzlePieceView: View {
    let riddle: Riddle
    let quadrant: Quadrant
    let isUnlocked: Bool
    let isCompleted: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // Back Face (Locked / Question)
                if !isCompleted {
                    VStack {
                        Image(systemName: isUnlocked ? "questionmark" : "lock.fill")
                            .font(.largeTitle)
                            .foregroundColor(isUnlocked ? .cryptoGreen : .gray)
                        
                        Text(isUnlocked ? riddle.label : "\(riddle.xpRequired) XP")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(isUnlocked ? .cryptoText : .gray)
                            .padding(.top, 5)
                    }
                    .frame(width: 150, height: 150)
                    .background(Color.cryptoNavy)
                    .overlay(
                        Rectangle()
                            .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                    )
                } else {
                // Front Face (Image Piece)
                     GeometryReader { geo in
                        DeveloperBadgeView()
                            .scaleEffect(1.5) // Scale up to fill the 300x300 simulated space
                            .frame(width: 300, height: 300)
                            .offset(offsetForQuadrant(quadrant))
                            .frame(width: 150, height: 150) // Clip frame
                            .clipped()
                    }
                    .frame(width: 150, height: 150)
                }
            }
            .rotation3DEffect(
                .degrees(isCompleted ? 180 : 0),
                axis: (x: 0.0, y: 1.0, z: 0.0)
            )
            .animation(.easeInOut(duration: 0.6), value: isCompleted)
        }
        .disabled(isCompleted || !isUnlocked)
    }
    
    func offsetForQuadrant(_ quadrant: Quadrant) -> CGSize {
        switch quadrant {
        case .topLeft: return CGSize(width: 0, height: 0)
        case .topRight: return CGSize(width: -150, height: 0)
        case .bottomLeft: return CGSize(width: 0, height: -150)
        case .bottomRight: return CGSize(width: -150, height: -150)
        }
    }
}
