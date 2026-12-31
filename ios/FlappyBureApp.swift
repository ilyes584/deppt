import SwiftUI
import Combine

@main
struct FlappyBureApp: App {
    var body: some Scene {
        WindowGroup { GameView() }
    }
}

struct Pipe: Identifiable {
    let id = UUID()
    var x: CGFloat
    let gapY: CGFloat
    var counted = false
}

final class GameModel: ObservableObject {
    @Published var birdY: CGFloat = 0
    @Published var score = 0
    @Published var best = 0
    @Published var started = false
    @Published var over = false
    @Published var pipes: [Pipe] = []
    private var velocity: CGFloat = 0
    private var last = Date()

    func reset(size: CGSize) {
        birdY = size.height * 0.45
        velocity = 0
        score = 0
        pipes = [Pipe(x: size.width, gapY: size.height * 0.48)]
        started = true
        over = false
        last = Date()
    }

    func flap(size: CGSize) {
        if !started || over { reset(size: size) }
        else { velocity = -470 }
    }

    func tick(size: CGSize) {
        guard started && !over && size.width > 0 else { return }
        let now = Date()
        let dt = min(CGFloat(now.timeIntervalSince(last)), 0.035)
        last = now
        let w = size.width, h = size.height
        let birdX = w * 0.28, radius = w * 0.035
        let gap = h * 0.25, pipeW = w * 0.16
        velocity += 1450 * dt
        birdY += velocity * dt

        for i in pipes.indices {
            pipes[i].x -= 190 * dt
            if !pipes[i].counted && pipes[i].x + pipeW < birdX {
                pipes[i].counted = true
                score += 1
                best = max(best, score)
            }
            if birdX + radius > pipes[i].x && birdX - radius < pipes[i].x + pipeW &&
                (birdY - radius < pipes[i].gapY - gap / 2 || birdY + radius > pipes[i].gapY + gap / 2) {
                over = true
            }
        }
        pipes.removeAll { $0.x + pipeW < 0 }
        if pipes.isEmpty || pipes[pipes.count - 1].x < w * 0.58 {
            pipes.append(Pipe(x: w + pipeW, gapY: h * CGFloat.random(in: 0.28...0.64)))
        }
        if birdY - radius < 0 || birdY + radius > h * 0.9 { over = true }
        if over { best = max(best, score) }
    }
}

struct GameView: View {
    @StateObject private var game = GameModel()
    private let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                Color(red: 112/255, green: 199/255, blue: 236/255)
                Circle().fill(.white).frame(width: size.width * 0.14).position(x: size.width * 0.2, y: size.height * 0.16)
                Circle().fill(.white).frame(width: size.width * 0.10).position(x: size.width * 0.27, y: size.height * 0.15)

                ForEach(game.pipes) { pipe in
                    let gap = size.height * 0.25
                    let pw = size.width * 0.16
                    Rectangle().fill(Color(red: 35/255, green: 163/255, blue: 68/255))
                        .frame(width: pw, height: max(0, pipe.gapY - gap/2))
                        .position(x: pipe.x + pw/2, y: max(0, pipe.gapY - gap/2)/2)
                    Rectangle().fill(Color(red: 35/255, green: 163/255, blue: 68/255))
                        .frame(width: pw, height: max(0, size.height * 0.9 - pipe.gapY - gap/2))
                        .position(x: pipe.x + pw/2, y: pipe.gapY + gap/2 + max(0, size.height * 0.9 - pipe.gapY - gap/2)/2)
                }

                Circle().fill(Color(red: 1, green: 210/255, blue: 45/255))
                    .frame(width: size.width * 0.07)
                    .position(x: size.width * 0.28, y: game.birdY == 0 ? size.height * 0.45 : game.birdY)
                Rectangle().fill(Color(red: 240/255, green: 110/255, blue: 30/255))
                    .frame(width: size.width * 0.025, height: size.width * 0.007)
                    .position(x: size.width * 0.28 + size.width * 0.035, y: (game.birdY == 0 ? size.height * 0.45 : game.birdY) + size.width * 0.007)

                VStack {
                    Text("\(game.score)").font(.system(size: size.width * 0.12, weight: .bold)).foregroundStyle(.white)
                    Spacer()
                    if !game.started || game.over {
                        Text(game.over ? "PERDU !" : "FLAPPYBURE")
                            .font(.system(size: size.width * 0.075, weight: .bold))
                            .foregroundStyle(Color(red: 35/255, green: 45/255, blue: 55/255))
                        Text(game.over ? "Score : \(game.score)  Record : \(game.best)" : "Touche pour voler")
                            .font(.system(size: size.width * 0.043))
                            .foregroundStyle(.black)
                        if game.over { Text("Touche pour rejouer").foregroundStyle(.black) }
                    }
                    Spacer()
                    Rectangle().fill(Color(red: 83/255, green: 177/255, blue: 64/255)).frame(height: size.height * 0.025)
                    Rectangle().fill(Color(red: 220/255, green: 187/255, blue: 112/255)).frame(height: size.height * 0.075)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { game.flap(size: size) }
            .onReceive(timer) { _ in game.tick(size: size) }
            .ignoresSafeArea()
        }
        .statusBarHidden()
    }
}
