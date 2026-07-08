import SwiftUI

/// Symbol match (SDMT) — thinking-speed test. A fixed symbol→digit key sits at
/// the top; the user taps the digit matching the prompted symbol, scoring as
/// many correct as possible before the 90-second timer runs out.
struct SDMTView: View {
    @Environment(\.dismiss) private var dismiss

    private let symbols = ["◐", "◇", "△", "☆", "♥", "▢", "◍", "⬡", "⌘"]
    @State private var current = Int.random(in: 0..<9)
    @State private var score = 0
    @State private var secondsLeft = 90
    @State private var started = false
    @State private var lastWrong: Int? = nil
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: 22) {
                    keyGrid
                    prompt
                    answerPad
                }
                .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 24)
            }
        }
        .background(Theme.cream.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onReceive(timer) { _ in
            guard started, secondsLeft > 0 else { return }
            secondsLeft -= 1
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Text("‹").font(.system(size: 22, weight: .semibold)).foregroundColor(Color(hex: 0x8A7266))
                    .frame(width: 34, height: 34)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: 0xF4E7DC)))
            }
            Text("Symbol Match").font(Theme.display(18, .semibold)).foregroundColor(Theme.ink)
            Spacer()
            Text(String(format: "⏱ %d:%02d", secondsLeft / 60, secondsLeft % 60))
                .font(Theme.display(13, .heavy)).foregroundColor(secondsLeft <= 10 ? Theme.coralRed : Theme.brown)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(Capsule().fill(Theme.card))
        }
        .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 6)
    }

    private var keyGrid: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("KEY").font(Theme.display(11, .heavy)).foregroundColor(Theme.brownDim)
            HStack(spacing: 6) {
                ForEach(0..<9) { i in
                    VStack(spacing: 2) {
                        Text(symbols[i]).font(.system(size: 20)).foregroundColor(Theme.purple)
                        Rectangle().fill(Color(hex: 0xEAD9CC)).frame(height: 1)
                        Text("\(i + 1)").font(Theme.display(15, .bold)).foregroundColor(Theme.ink)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Theme.card))
                }
            }
        }
    }

    private var prompt: some View {
        VStack(spacing: 8) {
            Text(started ? "What number matches?" : "Tap Start, then match each symbol")
                .font(Theme.display(14, .semibold)).foregroundColor(Theme.brown)
            Text(symbols[current]).font(.system(size: 78)).foregroundColor(Theme.purple)
                .frame(maxWidth: .infinity).padding(.vertical, 20)
                .background(RoundedRectangle(cornerRadius: 22).fill(Theme.card).shadow(color: Theme.cardShadow, radius: 8, y: 6))
            Text("Score: \(score)").font(Theme.display(15, .heavy)).foregroundColor(Theme.coralRed)
        }
    }

    private var answerPad: some View {
        Group {
            if started && secondsLeft > 0 {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                    ForEach(1...9, id: \.self) { n in
                        Button { answer(n) } label: {
                            Text("\(n)").font(Theme.display(24, .bold))
                                .foregroundColor(lastWrong == n ? .white : Theme.ink)
                                .frame(maxWidth: .infinity).padding(.vertical, 16)
                                .background(RoundedRectangle(cornerRadius: 14).fill(lastWrong == n ? Theme.coralRed : Theme.card))
                        }.buttonStyle(.plain)
                    }
                }
            } else if secondsLeft <= 0 {
                VStack(spacing: 12) {
                    Text("Time's up! 🎉").font(Theme.display(22, .bold)).foregroundColor(Theme.ink)
                    Text("You matched \(score) symbols").font(Theme.display(15, .semibold)).foregroundColor(Theme.brown)
                    Button { restart() } label: {
                        Text("Play again").font(Theme.display(16, .bold)).foregroundColor(.white)
                            .padding(.horizontal, 28).padding(.vertical, 12)
                            .background(Capsule().fill(Theme.coralRed))
                    }
                }.padding(.top, 8)
            } else {
                Button { started = true } label: {
                    Text("Start · 90 sec").font(Theme.display(17, .semibold)).foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding(15)
                        .background(RoundedRectangle(cornerRadius: 18).fill(Theme.purple))
                }
            }
        }
    }

    private func answer(_ n: Int) {
        guard started, secondsLeft > 0 else { return }
        if n == current + 1 {
            score += 1; lastWrong = nil
            current = Int.random(in: 0..<9)
        } else {
            lastWrong = n
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { lastWrong = nil }
        }
    }

    private func restart() {
        score = 0; secondsLeft = 90; started = true; lastWrong = nil
        current = Int.random(in: 0..<9)
    }
}
