import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct ElCortezLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        ElCortezProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct ElCortezBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct ElCortezProgressBar: View {
    let value: Double
    @State private var shimmerOffset: CGFloat = -1
    @State private var pulseOpacity: Double = 0.3

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
                .onAppear {
                    startAnimations()
                }
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#1A0A0A"), Color(hex: "#2D1414"), Color(hex: "#1A0A0A"),
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#8B4513").opacity(0.8),
                                Color(hex: "#DAA520").opacity(0.6),
                                Color(hex: "#8B4513").opacity(0.8),
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
            )
            .shadow(color: Color.black.opacity(0.6), radius: 4, x: 0, y: 2)
            .shadow(color: Color(hex: "#DAA520").opacity(0.1), radius: 8, x: 0, y: 0)
    }

    private func progressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основной градиент прогресса
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#FFD700"),
                            Color(hex: "#FFA500"),
                            Color(hex: "#FF8C00"),
                            Color(hex: "#DAA520"),
                            Color(hex: "#FFD700"),
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: width, height: height)

            // Анимированный блеск
            if value > 0 {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.clear,
                                Color.white.opacity(0.8),
                                Color.clear,
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: width * 0.3, height: height)
                    .offset(x: shimmerOffset * width)
                    .mask(
                        RoundedRectangle(cornerRadius: height / 2)
                            .frame(width: width, height: height)
                    )
            }

            // Пульсирующее свечение
            RoundedRectangle(cornerRadius: height / 2)
                .fill(Color(hex: "#FFD700"))
                .frame(width: width, height: height)
                .opacity(pulseOpacity)
                .blur(radius: 3)
        }
        .shadow(color: Color(hex: "#FFD700").opacity(0.6), radius: 8, x: 0, y: 0)
        .shadow(color: Color(hex: "#FFA500").opacity(0.4), radius: 4, x: 0, y: 2)
        .animation(.easeInOut(duration: 0.3), value: value)
    }

    private func startAnimations() {
        // Анимация блеска
        withAnimation(
            Animation.linear(duration: 2.0)
                .repeatForever(autoreverses: false)
        ) {
            shimmerOffset = 1.2
        }

        // Анимация пульсации
        withAnimation(
            Animation.easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
        ) {
            pulseOpacity = 0.1
        }
    }
}

// MARK: - Превью

#Preview("Vertical") {
    ElCortezLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    ElCortezLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
