import SwiftUI

struct SingleScoreView: View {
    @Binding var score: Int

    var body: some View {
        VStack {
            Spacer().frame(height: 30)

            Text("\(score)")
                .font(.system(size: 140, weight: .bold, design: .monospaced))
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())

            Spacer().frame(height: 10)

            HStack(spacing: 50) {
                Button {
                    score -= 1
                } label: {
                    Image(systemName: "minus.circle.fill")
                        // CLEANER: Treat it like a font
                        .font(.system(size: 110))
                        .foregroundStyle(.gray)
                }

                Button {
                    score += 1
                } label: {
                    Image(systemName: "plus.circle.fill")
                        // CLEANER: Treat it like a font
                        .font(.system(size: 110))
                        .foregroundStyle(.blue)
                }
            }

            Spacer()
        }
        .padding()
    }
}
