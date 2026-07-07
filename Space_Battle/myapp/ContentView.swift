import SwiftUI
import Combine

// MARK: - Modelos de Dados

struct Player: Identifiable {
    let id = UUID()
    var position: CGPoint
    var health: Int = 100
    var maxHealth: Int = 100
    var shield: Int = 0
    var weaponLevel: Int = 1
    var isInvulnerable: Bool = false
}

struct Enemy: Identifiable {
    let id = UUID()
    var position: CGPoint
    var type: EnemyType
    var health: Int
    var speed: CGFloat
    var points: Int
    var shootTimer: Double = 0
    
    enum EnemyType {
        case basic, fast, tank, shooter, boss
        
        var color: Color {
            switch self {
            case .basic: return .red
            case .fast: return .orange
            case .tank: return .purple
            case .shooter: return .pink
            case .boss: return .black
            }
        }
        
        var size: CGFloat {
            switch self {
            case .basic: return 40
            case .fast: return 30
            case .tank: return 60
            case .shooter: return 45
            case .boss: return 100
            }
        }
        
        var health: Int {
            switch self {
            case .basic: return 1
            case .fast: return 1
            case .tank: return 5
            case .shooter: return 2
            case .boss: return 50
            }
        }
        
        var speed: CGFloat {
            switch self {
            case .basic: return 2
            case .fast: return 5
            case .tank: return 1
            case .shooter: return 2
            case .boss: return 0.5
            }
        }
        
        var points: Int {
            switch self {
            case .basic: return 10
            case .fast: return 20
            case .tank: return 30
            case .shooter: return 25
            case .boss: return 500
            }
        }
    }
}

struct Bullet: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGVector
    var isPlayerBullet: Bool
    var damage: Int = 1
}

struct PowerUp: Identifiable {
    let id = UUID()
    var position: CGPoint
    var type: PowerUpType
    
    enum PowerUpType: CaseIterable {
        case health, shield, weapon, speed, bomb
        
        var emoji: String {
            switch self {
            case .health: return "❤️"
            case .shield: return "🛡️"
            case .weapon: return "⚡️"
            case .speed: return "💨"
            case .bomb: return "💣"
            }
        }
        
        var color: Color {
            switch self {
            case .health: return .red
            case .shield: return .blue
            case .weapon: return .yellow
            case .speed: return .cyan
            case .bomb: return .orange
            }
        }
    }
}

struct Star: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGFloat
    var speed: CGFloat
    var opacity: Double
}

struct Particle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGVector
    var color: Color
    var life: Double
    var size: CGFloat
}

// MARK: - ViewModel do Jogo

class GameViewModel: ObservableObject {
    @Published var player: Player
    @Published var enemies: [Enemy] = []
    @Published var bullets: [Bullet] = []
    @Published var powerUps: [PowerUp] = []
    @Published var stars: [Star] = []
    @Published var particles: [Particle] = []
    
    @Published var score: Int = 0
    @Published var highScore: Int = UserDefaults.standard.integer(forKey: "highScore")
    @Published var level: Int = 1
    @Published var isGameOver: Bool = false
    @Published var isPaused: Bool = false
    @Published var gameState: GameState = .menu
    
    enum GameState {
        case menu, playing, paused, gameOver, victory
    }
    
    private var timer: AnyCancellable?
    private var enemySpawnTimer: Double = 0
    private var bossSpawnTimer: Double = 0
    private var screenSize: CGSize = .zero
    private var lastShotTime: Date = Date()
    
    init() {
        player = Player(position: CGPoint(x: 200, y: 700))
        generateStars()
    }
    
    // MARK: - Controles
    
    func movePlayer(to position: CGPoint) {
        guard gameState == .playing else { return }
        let clampedX = max(30, min(screenSize.width - 30, position.x))
        let clampedY = max(50, min(screenSize.height - 100, position.y))
        player.position = CGPoint(x: clampedX, y: clampedY)
    }
    
    func shoot() {
        guard gameState == .playing else { return }
        
        // Cooldown entre tiros
        let now = Date()
        guard now.timeIntervalSince(lastShotTime) > 0.15 else { return }
        lastShotTime = now
        
        let bulletCount = min(player.weaponLevel, 5)
        let spread: CGFloat = CGFloat(bulletCount - 1) * 15
        
        for i in 0..<bulletCount {
            let offset = CGFloat(i) * 15 - spread / 2
            let bullet = Bullet(
                position: CGPoint(x: player.position.x + offset, y: player.position.y - 30),
                velocity: CGVector(dx: 0, dy: -10),
                isPlayerBullet: true,
                damage: player.weaponLevel > 3 ? 2 : 1
            )
            bullets.append(bullet)
        }
    }
    
    // MARK: - Game Loop
    
    func startGame(size: CGSize) {
        screenSize = size
        resetGame()
        gameState = .playing
        startTimer()
    }
    
    func resetGame() {
        player = Player(position: CGPoint(x: screenSize.width / 2, y: screenSize.height - 150))
        enemies.removeAll()
        bullets.removeAll()
        powerUps.removeAll()
        particles.removeAll()
        score = 0
        level = 1
        isGameOver = false
        enemySpawnTimer = 0
        bossSpawnTimer = 0
        lastShotTime = Date()
        generateStars()
    }
    
    func startTimer() {
        timer = Timer.publish(every: 1/60, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.update()
            }
    }
    
    func stopTimer() {
        timer?.cancel()
    }
    
    func pause() {
        isPaused.toggle()
        gameState = isPaused ? .paused : .playing
    }
    
    // MARK: - Update Loop
    
    private func update() {
        guard gameState == .playing else { return }
        
        updateStars()
        updateBullets()
        updateEnemies()
        updatePowerUps()
        updateParticles()
        checkCollisions()
        spawnEnemies()
        
        // Level progression
        if score > level * 500 {
            level += 1
            createExplosion(at: CGPoint(x: screenSize.width/2, y: screenSize.height/2), color: .yellow, count: 50)
        }
    }
    
    private func updateStars() {
        for i in stars.indices {
            stars[i].position.y += stars[i].speed
            if stars[i].position.y > screenSize.height {
                stars[i].position.y = 0
                stars[i].position.x = CGFloat.random(in: 0...screenSize.width)
            }
        }
    }
    
    private func updateBullets() {
        for i in bullets.indices.reversed() {
            bullets[i].position.x += bullets[i].velocity.dx
            bullets[i].position.y += bullets[i].velocity.dy
            
            if bullets[i].position.y < -50 || bullets[i].position.y > screenSize.height + 50 {
                bullets.remove(at: i)
            }
        }
    }
    
    private func updateEnemies() {
        for i in enemies.indices.reversed() {
            var enemy = enemies[i]
            
            // Movimento base
            enemy.position.y += enemy.speed
            
            // Padrões de movimento especiais
            switch enemy.type {
            case .fast:
                enemy.position.x += sin(enemy.position.y * 0.05) * 3
            case .shooter:
                enemy.shootTimer += 1/60
                if enemy.shootTimer > 2 {
                    enemy.shootTimer = 0
                    let bullet = Bullet(
                        position: enemy.position,
                        velocity: CGVector(dx: 0, dy: 4),
                        isPlayerBullet: false
                    )
                    bullets.append(bullet)
                }
            case .boss:
                enemy.position.x += sin(enemy.position.y * 0.02) * 2
            default:
                break
            }
            
            enemies[i] = enemy
            
            // Verificar se saiu da tela
            if enemy.position.y > screenSize.height + 100 {
                enemies.remove(at: i)
            }
        }
    }
    
    private func updatePowerUps() {
        for i in powerUps.indices.reversed() {
            powerUps[i].position.y += 2
            if powerUps[i].position.y > screenSize.height + 50 {
                powerUps.remove(at: i)
            }
        }
    }
    
    private func updateParticles() {
        for i in particles.indices.reversed() {
            particles[i].position.x += particles[i].velocity.dx
            particles[i].position.y += particles[i].velocity.dy
            particles[i].life -= 0.02
            
            if particles[i].life <= 0 {
                particles.remove(at: i)
            }
        }
    }
    
    // MARK: - Spawning
    
    private func spawnEnemies() {
        enemySpawnTimer += 1/60
        
        let spawnRate = max(0.5, 2.0 - Double(level) * 0.1)
        
        if enemySpawnTimer > spawnRate {
            enemySpawnTimer = 0
            spawnEnemy()
        }
        
        // Spawn boss a cada 5 níveis
        bossSpawnTimer += 1/60
        if level % 5 == 0 && bossSpawnTimer > 30 {
            bossSpawnTimer = 0
            spawnBoss()
        }
    }
    
    private func spawnEnemy() {
        let types: [Enemy.EnemyType] = [.basic, .fast, .tank, .shooter]
        let availableTypes = types.prefix(min(level + 1, types.count))
        let type = availableTypes.randomElement() ?? .basic
        
        let xPos = CGFloat.random(in: 50...(screenSize.width - 50))
        let enemy = Enemy(
            position: CGPoint(x: xPos, y: -50),
            type: type,
            health: type.health,
            speed: type.speed,
            points: type.points
        )
        enemies.append(enemy)
    }
    
    private func spawnBoss() {
        let boss = Enemy(
            position: CGPoint(x: screenSize.width/2, y: -100),
            type: .boss,
            health: 50,
            speed: 0.5,
            points: 500
        )
        enemies.append(boss)
    }
    
    // MARK: - Colisões
    
    private func checkCollisions() {
        // Balas do jogador vs inimigos
        for i in bullets.indices.reversed() where bullets[i].isPlayerBullet {
            for j in enemies.indices.reversed() {
                if distance(bullets[i].position, enemies[j].position) < enemies[j].type.size/2 + 10 {
                    // Hit!
                    enemies[j].health -= bullets[i].damage
                    createExplosion(at: enemies[j].position, color: enemies[j].type.color, count: 10)
                    
                    bullets.remove(at: i)
                    
                    if enemies[j].health <= 0 {
                        // Destruir inimigo
                        score += enemies[j].points
                        createExplosion(at: enemies[j].position, color: enemies[j].type.color, count: 30)
                        
                        // Chance de dropar power-up
                        if Int.random(in: 1...10) == 1 {
                            spawnPowerUp(at: enemies[j].position)
                        }
                        
                        enemies.remove(at: j)
                    }
                    break
                }
            }
        }
        
        // Balas inimigas vs jogador
        for i in bullets.indices.reversed() where !bullets[i].isPlayerBullet {
            if distance(bullets[i].position, player.position) < 30 && !player.isInvulnerable {
                playerHit(damage: 10)
                bullets.remove(at: i)
            }
        }
        
        // Inimigos vs jogador
        for i in enemies.indices.reversed() {
            if distance(enemies[i].position, player.position) < enemies[i].type.size/2 + 30 && !player.isInvulnerable {
                playerHit(damage: 20)
                createExplosion(at: enemies[i].position, color: .red, count: 20)
                enemies.remove(at: i)
            }
        }
        
        // Power-ups vs jogador
        for i in powerUps.indices.reversed() {
            if distance(powerUps[i].position, player.position) < 40 {
                applyPowerUp(powerUps[i].type)
                powerUps.remove(at: i)
            }
        }
    }
    
    private func playerHit(damage: Int) {
        if player.shield > 0 {
            player.shield -= damage
            if player.shield < 0 {
                player.health += player.shield
                player.shield = 0
            }
        } else {
            player.health -= damage
        }
        
        player.isInvulnerable = true
        createExplosion(at: player.position, color: .white, count: 20)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.player.isInvulnerable = false
        }
        
        if player.health <= 0 {
            gameOver()
        }
    }
    
    private func gameOver() {
        stopTimer()
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(highScore, forKey: "highScore")
        }
        gameState = .gameOver
        createExplosion(at: player.position, color: .orange, count: 100)
    }
    
    // MARK: - Power-ups
    
    private func spawnPowerUp(at position: CGPoint) {
        let type = PowerUp.PowerUpType.allCases.randomElement()!
        let powerUp = PowerUp(position: position, type: type)
        powerUps.append(powerUp)
    }
    
    private func applyPowerUp(_ type: PowerUp.PowerUpType) {
        switch type {
        case .health:
            player.health = min(player.maxHealth, player.health + 30)
        case .shield:
            player.shield = 50
        case .weapon:
            player.weaponLevel = min(5, player.weaponLevel + 1)
        case .speed:
            // Implementar velocidade de tiro aumentada
            break
        case .bomb:
            // Destruir todos os inimigos na tela
            for enemy in enemies {
                createExplosion(at: enemy.position, color: enemy.type.color, count: 30)
                score += enemy.points / 2
            }
            enemies.removeAll()
        }
    }
    
    // MARK: - Efeitos Visuais
    
    private func createExplosion(at position: CGPoint, color: Color, count: Int) {
        for _ in 0..<count {
            let particle = Particle(
                position: position,
                velocity: CGVector(
                    dx: CGFloat.random(in: -5...5),
                    dy: CGFloat.random(in: -5...5)
                ),
                color: color,
                life: 1.0,
                size: CGFloat.random(in: 2...6)
            )
            particles.append(particle)
        }
    }
    
    private func generateStars() {
        stars.removeAll()
        for _ in 0..<100 {
            let star = Star(
                position: CGPoint(x: CGFloat.random(in: 0...400), y: CGFloat.random(in: 0...900)),
                size: CGFloat.random(in: 1...3),
                speed: CGFloat.random(in: 0.5...3),
                opacity: Double.random(in: 0.3...1.0)
            )
            stars.append(star)
        }
    }
    
    // MARK: - Utilidades
    
    private func distance(_ p1: CGPoint, _ p2: CGPoint) -> CGFloat {
        sqrt(pow(p2.x - p1.x, 2) + pow(p2.y - p1.y, 2))
    }
}

// MARK: - Views

struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    @State private var screenSize: CGSize = .zero
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Fundo espacial
                SpaceBackgroundView(stars: viewModel.stars)
                
                // Elementos do jogo
                if viewModel.gameState == .playing || viewModel.gameState == .paused {
                    GameLayer(viewModel: viewModel)
                }
                
                // UI
                if viewModel.gameState == .playing {
                    GameHUD(viewModel: viewModel)
                }
                
                // Menus
                if viewModel.gameState == .menu {
                    MainMenuView(viewModel: viewModel, size: geometry.size)
                } else if viewModel.gameState == .paused {
                    PauseMenuView(viewModel: viewModel)
                } else if viewModel.gameState == .gameOver {
                    GameOverView(viewModel: viewModel, size: geometry.size)
                }
                
                // Gesture Handler Overlay - IMPORTANTE!
                if viewModel.gameState == .playing {
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    viewModel.movePlayer(to: value.location)
                                }
                        )
                        .simultaneousGesture(
                            TapGesture()
                                .onEnded { _ in
                                    viewModel.shoot()
                                }
                        )
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .onAppear {
                screenSize = geometry.size
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Componentes de UI

struct SpaceBackgroundView: View {
    let stars: [Star]
    
    var body: some View {
        Color.black
            .ignoresSafeArea()
        
        ForEach(stars) { star in
            Circle()
                .fill(Color.white)
                .frame(width: star.size, height: star.size)
                .position(star.position)
                .opacity(star.opacity)
        }
    }
}

struct GameLayer: View {
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        // Partículas
        ForEach(viewModel.particles) { particle in
            Circle()
                .fill(particle.color)
                .frame(width: particle.size, height: particle.size)
                .position(particle.position)
                .opacity(particle.life)
        }
        
        // Power-ups
        ForEach(viewModel.powerUps) { powerUp in
            Text(powerUp.type.emoji)
                .font(.system(size: 30))
                .position(powerUp.position)
                .shadow(color: powerUp.type.color, radius: 10)
        }
        
        // Balas
        ForEach(viewModel.bullets) { bullet in
            Capsule()
                .fill(bullet.isPlayerBullet ? Color.cyan : Color.red)
                .frame(width: 4, height: 12)
                .position(bullet.position)
                .shadow(color: bullet.isPlayerBullet ? .cyan : .red, radius: 5)
        }
        
        // Inimigos
        ForEach(viewModel.enemies) { enemy in
            ZStack {
                // Corpo do inimigo
                Circle()
                    .fill(enemy.type.color)
                    .frame(width: enemy.type.size, height: enemy.type.size)
                
                // Detalhes
                if enemy.type == .tank {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(.white.opacity(0.3))
                        .frame(width: enemy.type.size - 10, height: enemy.type.size - 10)
                } else if enemy.type == .shooter {
                    Circle()
                        .fill(.red)
                        .frame(width: 15, height: 15)
                } else if enemy.type == .boss {
                    Text("👾")
                        .font(.system(size: enemy.type.size))
                }
                
                // Barra de vida para bosses e tanks
                if enemy.type == .boss || enemy.type == .tank {
                    VStack {
                        Spacer()
                        Rectangle()
                            .fill(Color.red)
                            .frame(width: enemy.type.size, height: 4)
                            .overlay(
                                Rectangle()
                                    .fill(Color.green)
                                    .frame(width: enemy.type.size * CGFloat(enemy.health) / CGFloat(enemy.type.health), height: 4),
                                alignment: .leading
                            )
                    }
                    .frame(height: enemy.type.size)
                }
            }
            .position(enemy.position)
            .shadow(color: enemy.type.color, radius: 10)
        }
        
        // Jogador
        PlayerView(player: viewModel.player)
    }
}

struct PlayerView: View {
    let player: Player
    
    var body: some View {
        ZStack {
            // Efeito de escudo
            if player.shield > 0 {
                Circle()
                    .stroke(Color.blue.opacity(0.5), lineWidth: 3)
                    .frame(width: 80, height: 80)
                    .scaleEffect(1.2)
            }
            
            // Nave
            VStack(spacing: 0) {
                // Propulsor
                Triangle()
                    .fill(Color.orange)
                    .frame(width: 15, height: 20)
                    .offset(y: 10)
                    .opacity(0.8)
                
                // Corpo principal
                Path { path in
                    let width: CGFloat = 50
                    let height: CGFloat = 60
                    
                    path.move(to: CGPoint(x: width/2, y: 0))
                    path.addLine(to: CGPoint(x: width, y: height))
                    path.addLine(to: CGPoint(x: width/2, y: height - 10))
                    path.addLine(to: CGPoint(x: 0, y: height))
    
                }
                .fill(
                    LinearGradient(
                        colors: [.cyan, .blue],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 50, height: 60)
                .shadow(color: .cyan, radius: player.isInvulnerable ? 20 : 10)
                .opacity(player.isInvulnerable ? 0.5 : 1.0)
                
                // Asas
                HStack(spacing: 5) {
                    WingShape()
                        .fill(Color.blue.opacity(0.8))
                        .frame(width: 20, height: 30)
                    
                    Spacer()
                    
                    WingShape()
                        .fill(Color.blue.opacity(0.8))
                        .frame(width: 20, height: 30)
                }
                .frame(width: 70)
                .offset(y: -20)
            }
        }
        .position(player.position)
    }
}

struct WingShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height/2))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width/2, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.closeSubpath()
        return path
    }
}

struct GameHUD: View {
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        VStack {
            HStack {
                // Score
                VStack(alignment: .leading, spacing: 5) {
                    Text("SCORE")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Text("\(viewModel.score)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                // Botão Pausa
                Button {
                    viewModel.pause()
                } label: {
                    Image(systemName: "pause.circle.fill")
                        .font(.system(size: 35))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                // Nível
                VStack(alignment: .trailing, spacing: 5) {
                    Text("LEVEL")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Text("\(viewModel.level)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.yellow)
                }
            }
            .padding(.horizontal)
            .padding(.top, 50)
            
            Spacer()
            
            // Barra de vida e escudo
            VStack(spacing: 10) {
                // Vida
                HStack {
                    Text("❤️")
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .cornerRadius(5)
                            
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [.red, .pink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geo.size.width * CGFloat(viewModel.player.health) / CGFloat(viewModel.player.maxHealth))
                                .cornerRadius(5)
                        }
                    }
                    .frame(height: 15)
                    
                    Text("\(viewModel.player.health)/\(viewModel.player.maxHealth)")
                        .font(.caption)
                        .foregroundColor(.white)
                        .frame(width: 50)
                }
                
                // Escudo
                if viewModel.player.shield > 0 {
                    HStack {
                        Text("🛡️")
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                                    .cornerRadius(5)
                                
                                Rectangle()
                                    .fill(Color.blue)
                                    .frame(width: geo.size.width * CGFloat(viewModel.player.shield) / 50)
                                    .cornerRadius(5)
                            }
                        }
                        .frame(height: 10)
                    }
                }
                
                // Arma
                HStack {
                    Text("⚡️ Arma: \(viewModel.player.weaponLevel)")
                        .font(.caption)
                        .foregroundColor(.yellow)
                    Spacer()
                }
            }
            .padding()
            .background(Color.black.opacity(0.5))
            .cornerRadius(15)
            .padding()
        }
    }
}

// MARK: - Menus

struct MainMenuView: View {
    @ObservedObject var viewModel: GameViewModel
    let size: CGSize
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                Text("🚀")
                    .font(.system(size: 100))
                
                Text("SPACE SHOOTER")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.cyan, .blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("DELUXE")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.yellow)
                
                Spacer()
                
                VStack(spacing: 15) {
                    Text("High Score: \(viewModel.highScore)")
                        .font(.title3)
                        .foregroundColor(.gray)
                    
                    Button {
                        viewModel.startGame(size: size)
                    } label: {
                        Text("JOGAR")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(width: 200, height: 60)
                            .background(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(30)
                            .shadow(color: .blue, radius: 10)
                    }
                    
                    // Controles explicados
                    VStack(spacing: 8) {
                        HStack {
                            Image(systemName: "hand.tap.fill")
                            Text("Toca e arrasta para mover")
                        }
                        HStack {
                            Image(systemName: "bolt.fill")
                            Text("Toca rapidamente para disparar")
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.top, 20)
                }
                
                Spacer()
            }
        }
    }
}

struct PauseMenuView: View {
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("PAUSADO")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)
                
                Button {
                    viewModel.pause()
                } label: {
                    Text("CONTINUAR")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(width: 200, height: 60)
                        .background(Color.green)
                        .cornerRadius(30)
                }
                
                Button {
                    viewModel.gameState = .menu
                    viewModel.stopTimer()
                } label: {
                    Text("MENU PRINCIPAL")
                        .font(.title3)
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(Color.red.opacity(0.8))
                        .cornerRadius(25)
                }
            }
        }
    }
}

struct GameOverView: View {
    @ObservedObject var viewModel: GameViewModel
    let size: CGSize
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Text("💥")
                    .font(.system(size: 80))
                
                Text("GAME OVER")
                    .font(.system(size: 45, weight: .black))
                    .foregroundColor(.red)
                
                VStack(spacing: 10) {
                    Text("Score Final")
                        .font(.title3)
                        .foregroundColor(.gray)
                    
                    Text("\(viewModel.score)")
                        .font(.system(size: 50, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    if viewModel.score == viewModel.highScore && viewModel.score > 0 {
                        Text("🎉 NOVO RECORDE! 🎉")
                            .font(.headline)
                            .foregroundColor(.yellow)
                            .padding(10)
                            .background(Color.yellow.opacity(0.2))
                            .cornerRadius(10)
                    }
                }
                
                Text("Nível Alcançado: \(viewModel.level)")
                    .font(.title3)
                    .foregroundColor(.cyan)
                
                Spacer()
                
                VStack(spacing: 15) {
                    Button {
                        viewModel.startGame(size: size)
                    } label: {
                        Text("TENTAR NOVAMENTE")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(width: 250, height: 60)
                            .background(
                                LinearGradient(
                                    colors: [.green, .mint],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(30)
                    }
                    
                    Button {
                        viewModel.gameState = .menu
                    } label: {
                        Text("MENU PRINCIPAL")
                            .font(.title3)
                            .foregroundColor(.white)
                            .frame(width: 250, height: 50)
                            .background(Color.gray.opacity(0.5))
                            .cornerRadius(25)
                    }
                }
                
                Spacer()
            }
            .padding()
        }
    }
}

// Preview
#Preview {
    ContentView()
}
