import SwiftUI

struct SingleScoreView: View {
    @Binding var score: Int

    var body: some View {
        VStack {
            Spacer().frame(height: 40)

            Text("\(score)")
                .font(.system(size: 140, weight: .bold, design: .monospaced))
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText()) // Adds a nice animation when number changes

            Spacer().frame(height: 40)

            HStack(spacing: 60) {
                Button {
                    score -= 1
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .resizable()
                        .frame(width: 100, height: 100)
                        .foregroundColor(.secondary)
                }

                Button {
                    score += 1
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .resizable()
                        .frame(width: 100, height: 100)
                        .foregroundColor(.blue)
                }
            }

            Spacer()
        }
        .padding()
    }
}
