
import SwiftUI

struct DeveloperBadgeView: View {
    var body: some View {
        ZStack {
            // Hexagon Background
            Polygon(sides: 6)
                .fill(LinearGradient(gradient: Gradient(colors: [Color.cryptoNavy, Color.black]), startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 200, height: 230)
                .shadow(color: .cryptoGreen.opacity(0.5), radius: 10, x: 0, y: 0)
                .overlay(
                    Polygon(sides: 6)
                        .stroke(LinearGradient(gradient: Gradient(colors: [.cryptoGreen, .cryptoBlue]), startPoint: .top, endPoint: .bottom), lineWidth: 4)
                        .frame(width: 200, height: 230)
                )

            // Inner Tech Details
            VStack(spacing: 5) {
                Image(systemName: "cpu")
                    .font(.system(size: 60))
                    .foregroundColor(.white)
                    .shadow(color: .cryptoGreen, radius: 10)
                
                Text("MASTER")
                    .font(.system(size: 20, weight: .black, design: .monospaced))
                    .foregroundColor(.cryptoGreen)
                
                Text("DEVELOPER")
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .tracking(2)
                
                HStack(spacing: 3) {
                    ForEach(0..<5) { _ in
                        Circle()
                            .fill(Color.cryptoGreen)
                            .frame(width: 6, height: 6)
                    }
                }
                .padding(.top, 10)
            }
        }
    }
}

// Helper Shape for Hexagon
struct Polygon: Shape {
    var sides: Int
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.width / 2, y: rect.height / 2)
        let radius = min(rect.width, rect.height) / 2
        let angle = (2.0 * .pi) / Double(sides)
        
        // Start at top vertex
        let startPoint = CGPoint(
            x: center.x + radius * cos(-.pi / 2),
            y: center.y + radius * sin(-.pi / 2)
        )
        
        path.move(to: startPoint)
        
        for i in 1..<sides {
            let x = center.x + radius * cos(Double(i) * angle - .pi / 2)
            let y = center.y + radius * sin(Double(i) * angle - .pi / 2)
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.closeSubpath()
        return path
    }
}
