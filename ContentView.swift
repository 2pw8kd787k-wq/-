// LiquidGlassNavBar.swift — Конок: Доставка еды
// Requires: Xcode 26+, iOS 26 SDK, deployment target iOS 26.0+
//
// SETUP:
//   1. Создай проект в Xcode 26 (iOS App, SwiftUI, Swift)
//   2. В Assets.xcassets добавь изображение с именем "konok_banner" (твой IMG_8207.jpeg)
//   3. Замени содержимое ContentView.swift на этот файл
//   4. Deployment Target → iOS 26.0

import SwiftUI

// ============================================================
// MARK: - Цвета приложения "Конок"
// ============================================================

extension Color {
    static let konokGreen      = Color(hex: "#1F4D3A")
    static let konokCream      = Color(hex: "#F3E7D3")
    static let konokGold       = Color(hex: "#C8A96B")
    static let konokTerracotta = Color(hex: "#B55239")
    static let konokBrown      = Color(hex: "#4A2C21")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// ============================================================
// MARK: - Модели
// ============================================================

struct Banner: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let badge: String
    let bgColor: Color
    let accentColor: Color
    let imageName: String?
}

// ============================================================
// MARK: - Главная точка входа
// ============================================================

struct ContentView: View {
    var body: some View {
        KonokTabView()
    }
}

// ============================================================
// MARK: - Tab View (3 раздела)
// ============================================================

struct KonokTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(value: 0) {
                HomeView()
            } label: {
                KonokLogoTabIcon()
            }

            Tab("Корзина", systemImage: "basket", value: 1) {
                CartPlaceholderView()
            }

            Tab("Профиль", systemImage: "person.circle", value: 2) {
                ProfilePlaceholderView()
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}

// ============================================================
// MARK: - Иконка логотипа для таб-бара
// ============================================================

struct KonokLogoTabIcon: View {
    var body: some View {
        VStack(spacing: 3) {
            KonokDomeShape()
                .frame(width: 28, height: 26)
            Text("Главная")
                .font(.system(size: 10))
        }
        .foregroundStyle(.primary)
    }
}

struct KonokDomeShape: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height

            // Основание
            var base = Path()
            base.addRoundedRect(
                in: CGRect(x: w * 0.1, y: h * 0.55, width: w * 0.8, height: h * 0.45),
                cornerSize: CGSize(width: 2, height: 2)
            )
            context.fill(base, with: .foreground)

            // Купол
            var dome = Path()
            dome.move(to: CGPoint(x: w * 0.15, y: h * 0.55))
            dome.addCurve(
                to: CGPoint(x: w * 0.85, y: h * 0.55),
                control1: CGPoint(x: w * 0.15, y: h * 0.05),
                control2: CGPoint(x: w * 0.85, y: h * 0.05)
            )
            dome.closeSubpath()
            context.fill(dome, with: .foreground)

            // Шпиль
            var spire = Path()
            spire.move(to: CGPoint(x: w * 0.5, y: 0))
            spire.addLine(to: CGPoint(x: w * 0.44, y: h * 0.12))
            spire.addLine(to: CGPoint(x: w * 0.56, y: h * 0.12))
            spire.closeSubpath()
            context.fill(spire, with: .foreground)
        }
    }
}

// ============================================================
// MARK: - Главный экран
// ============================================================

struct HomeView: View {
    @State private var currentBanner = 0

    private let banners: [Banner] = [
        Banner(
            title: "СКИДКА 20%",
            subtitle: "на первый заказ",
            badge: "Добро пожаловать!",
            bgColor: .konokGreen,
            accentColor: .konokGold,
            imageName: "konok_banner"
        ),
        Banner(
            title: "БЕСПЛАТНАЯ\nДОСТАВКА",
            subtitle: "при заказе от 1200 ₽",
            badge: "от 1200 ₽",
            bgColor: .konokBrown,
            accentColor: .konokGold,
            imageName: "konok_banner"
        ),
        Banner(
            title: "СКИДКА 10%",
            subtitle: "в день рождения",
            badge: "Праздник 🎂",
            bgColor: .konokTerracotta,
            accentColor: .konokCream,
            imageName: "konok_banner"
        ),
        Banner(
            title: "ХИТ СЕЗОНА",
            subtitle: "Плов, манты, лагман",
            badge: "Новинки",
            bgColor: Color(hex: "#2C5F47"),
            accentColor: .konokGold,
            imageName: "konok_banner"
        ),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BannerCarousel(banners: banners, currentIndex: $currentBanner)
                        .padding(.top, 12)

                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeader(title: "Популярное", buttonLabel: "Смотреть всё")
                        CategoryScrollView()

                        SectionHeader(title: "Акции", buttonLabel: "Все акции")
                        PromoBlocksView()
                    }
                    .padding(.top, 24)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 120)
                }
            }
            .background(Color.konokCream.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        // открыть выбор адреса
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                                .font(.caption)
                                .foregroundStyle(Color.konokGreen)
                            VStack(alignment: .leading, spacing: 0) {
                                Text("Доставка")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                HStack(spacing: 2) {
                                    Text("ул. Пушкина, д. 12")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(Color.konokBrown)
                                    Image(systemName: "chevron.down")
                                        .font(.caption2)
                                        .foregroundStyle(Color.konokBrown)
                                }
                            }
                        }
                    }
                }

                ToolbarSpacer(.fixed)

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Уведомления", systemImage: "bell") { }
                        .foregroundStyle(Color.konokBrown)
                }
            }
        }
    }
}

// ============================================================
// MARK: - Карусель баннеров
// ============================================================

struct BannerCarousel: View {
    let banners: [Banner]
    @Binding var currentIndex: Int

    var body: some View {
        VStack(spacing: 10) {
            TabView(selection: $currentIndex) {
                ForEach(banners.indices, id: \.self) { index in
                    BannerCard(banner: banners[index])
                        .tag(index)
                        .padding(.horizontal, 16)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 186)

            HStack(spacing: 6) {
                ForEach(banners.indices, id: \.self) { index in
                    Capsule()
                        .fill(index == currentIndex
                              ? Color.konokGreen
                              : Color.konokGreen.opacity(0.25))
                        .frame(width: index == currentIndex ? 20 : 6, height: 6)
                        .animation(.spring(response: 0.3), value: currentIndex)
                }
            }
        }
    }
}

// ============================================================
// MARK: - Карточка баннера
// ============================================================

struct BannerCard: View {
    let banner: Banner

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Фон — изображение или градиент
            if let name = banner.imageName, UIImage(named: name) != nil {
                Image(name)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                LinearGradient(
                    colors: [banner.bgColor, banner.bgColor.opacity(0.75)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // Затемнение для читаемости
            LinearGradient(
                colors: [
                    Color.black.opacity(0.6),
                    Color.black.opacity(0.1),
                    Color.clear
                ],
                startPoint: .bottomLeading,
                endPoint: .topTrailing
            )

            // Текст
            VStack(alignment: .leading, spacing: 4) {
                Text(banner.badge)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(banner.bgColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(banner.accentColor)
                    .clipShape(Capsule())

                Text(banner.title)
                    .font(.title2)
                    .fontWeight(.heavy)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .shadow(color: Color.black.opacity(0.3), radius: 2, x: 0, y: 1)

                Text(banner.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.9))
                    .shadow(color: Color.black.opacity(0.3), radius: 1, x: 0, y: 0)
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 186)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 4)
    }
}

// ============================================================
// MARK: - Компоненты главного экрана
// ============================================================

// ИСПРАВЛЕНО: переименовано поле action → buttonLabel
struct SectionHeader: View {
    let title: String
    let buttonLabel: String

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(Color.konokBrown)
            Spacer()
            Button(buttonLabel) { }
                .font(.subheadline)
                .foregroundStyle(Color.konokGreen)
        }
    }
}

struct CategoryScrollView: View {
    private let categories: [(String, String)] = [
        ("Плов", "flame"),
        ("Манты", "circle.hexagongrid"),
        ("Лагман", "staroflife"),
        ("Шашлык", "fork.knife"),
        ("Салаты", "leaf"),
        ("Выпечка", "birthday.cake"),
    ]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.0) { name, icon in
                    VStack(spacing: 8) {
                        Image(systemName: icon)
                            .font(.title2)
                            .foregroundStyle(Color.konokGreen)
                            .frame(width: 60, height: 60)
                            .background(Color.konokGreen.opacity(0.1))
                            .clipShape(Circle())
                        Text(name)
                            .font(.caption)
                            .foregroundStyle(Color.konokBrown)
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

struct PromoBlocksView: View {
    var body: some View {
        HStack(spacing: 12) {
            PromoBlock(title: "Бесплатная\nдоставка", icon: "bicycle",  color: .konokGreen)
            PromoBlock(title: "Новинки\nменю",       icon: "sparkles", color: .konokTerracotta)
        }
    }
}

struct PromoBlock: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
            Spacer()
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Color.white.opacity(0.8))
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(color)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// ============================================================
// MARK: - Заглушки для Корзины и Профиля
// ============================================================

struct CartPlaceholderView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Корзина пуста",
                systemImage: "basket",
                description: Text("Добавь блюда из меню,\nи они появятся здесь")
            )
            .navigationTitle("Корзина")
            .background(Color.konokCream.ignoresSafeArea())
        }
    }
}

struct ProfilePlaceholderView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Профиль",
                systemImage: "person.circle",
                description: Text("Войди в аккаунт,\nчтобы видеть заказы и бонусы")
            )
            .navigationTitle("Профиль")
            .background(Color.konokCream.ignoresSafeArea())
        }
    }
}

// ============================================================
// MARK: - Preview
// ============================================================

#Preview {
    ContentView()
}
