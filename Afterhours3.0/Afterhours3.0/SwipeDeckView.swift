import SwiftUI

struct AHPost: Identifiable {
    let id = UUID()
    var author: String
    var authorHandle: String
    var authorAvatarSymbol: String
    var authorAvatarTheme: AvatarTheme
    let isAnonymous: Bool
    let rating: Int
    let title: String
    let descriptionText: String
    let position: String
    let durationMinutes: Int
    let roundsCount: Int
    let linkedPostTitle: String?
    var collaboratorHandle: String?
    var reactionCounts: [String: Int]
    let gradient: [Color]
    let hidesTitle: Bool
}

extension AHPost {
    static let sample: [AHPost] = [
        AHPost(
            author: "@midnightmuse",
            authorHandle: "@midnightmuse",
            authorAvatarSymbol: "moon.fill",
            authorAvatarTheme: .violet,
            isAnonymous: false,
            rating: 5,
            title: "The candle had one job",
            descriptionText: "Soft lighting, high confidence, and a setup failure dramatic enough to improve the story.",
            position: "Missionary",
            durationMinutes: 24,
            roundsCount: 3,
            linkedPostTitle: "Round two later",
            collaboratorHandle: "@velvetnote",
            reactionCounts: ["🔥": 132, "😂": 51, "🙈": 84],
            gradient: [
                Color(red: 1.00, green: 0.88, blue: 0.78),
                Color(red: 1.00, green: 0.42, blue: 0.60),
                Color(red: 0.36, green: 0.10, blue: 0.24)
            ],
            hidesTitle: true
        ),
        AHPost(
            author: "Anonymous",
            authorHandle: "@shadowguest",
            authorAvatarSymbol: "theatermasks.fill",
            authorAvatarTheme: .violet,
            isAnonymous: true,
            rating: 4,
            title: "Mystery guest, five-star confidence",
            descriptionText: "No names, no breadcrumbs, just enough detail to keep you digging through the deck.",
            position: "Doggy",
            durationMinutes: 18,
            roundsCount: 2,
            linkedPostTitle: nil,
            collaboratorHandle: nil,
            reactionCounts: ["👀": 24, "🔥": 76, "😳": 17],
            gradient: [
                Color(red: 0.92, green: 0.91, blue: 1.00),
                Color(red: 0.50, green: 0.58, blue: 1.00),
                Color(red: 0.08, green: 0.10, blue: 0.18)
            ],
            hidesTitle: true
        ),
        AHPost(
            author: "@velvetnote",
            authorHandle: "@velvetnote",
            authorAvatarSymbol: "heart.fill",
            authorAvatarTheme: .pink,
            isAnonymous: false,
            rating: 4,
            title: "Rain check became rain yes",
            descriptionText: "The vibe was softer than expected and much more memorable because of it.",
            position: "Spooning",
            durationMinutes: 31,
            roundsCount: 1,
            linkedPostTitle: "Same night recap",
            collaboratorHandle: nil,
            reactionCounts: ["💗": 62, "☔": 18, "🔥": 21],
            gradient: [
                Color(red: 1.00, green: 0.94, blue: 0.84),
                Color(red: 0.56, green: 0.51, blue: 1.00),
                Color(red: 0.18, green: 0.13, blue: 0.34)
            ],
            hidesTitle: true
        ),
        AHPost(
            author: "@glasshour",
            authorHandle: "@glasshour",
            authorAvatarSymbol: "sparkles",
            authorAvatarTheme: .blue,
            isAnonymous: false,
            rating: 3,
            title: "Brunch plans were optimistic",
            descriptionText: "A very strong night immediately followed by weak calendar decisions.",
            position: "Cowgirl",
            durationMinutes: 15,
            roundsCount: 4,
            linkedPostTitle: nil,
            collaboratorHandle: "@midnightmuse",
            reactionCounts: ["😂": 40, "🥂": 13, "💀": 7],
            gradient: [
                Color(red: 1.00, green: 0.90, blue: 0.84),
                Color(red: 1.00, green: 0.55, blue: 0.62),
                Color(red: 0.33, green: 0.12, blue: 0.18)
            ],
            hidesTitle: true
        )
    ]
}

struct SwipeDeckView: View {
    @EnvironmentObject private var appState: AppState
    @State private var reactionTrayPostID: UUID? = nil

    private var hotbar: [String] {
        appState.currentUser?.reactionHotbar ?? ["😍", "😂", "🔥", "😳", "🙈", "💀"]
    }

    var body: some View {
        ZStack {
            AHBackground()

            VStack(spacing: 16) {
                header
                deckArea
                bottomSection
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("AFTERHOURS · SWIPE ONLY")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))

                Text("Discover")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Text("Swipe sideways to browse. Swipe up to react. Swipe down to hide reactions. Hold the line to peek.")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.68))
            }

            Spacer()

            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(.white.opacity(0.10), lineWidth: 1)
                    )
                    .frame(width: 44, height: 44)

                Image(systemName: "sparkles")
                    .foregroundStyle(.white)
            }
        }
    }

    private var deckArea: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(.white.opacity(0.03))
                .overlay(
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .stroke(.white.opacity(0.06), lineWidth: 1)
                )

            if appState.posts.isEmpty {
                VStack(spacing: 10) {
                    Text("You've seen them all.")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(.white)

                    Text("Tap shuffle to refill the deck.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding()
            } else {
                ZStack {
                    ForEach(Array(appState.posts.prefix(3).enumerated()), id: \.element.id) { index, post in
                        SwipeCardView(
                            post: post,
                            isTopCard: index == 0,
                            revealSignal: appState.revealSignal,
                            reactionsVisible: reactionTrayPostID == post.id,
                            onRemove: {
                                withAnimation(.spring(response: 0.30, dampingFraction: 0.85)) {
                                    reactionTrayPostID = nil
                                }
                                appState.removeTopCard()
                            },
                            onRevealReactions: {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                    reactionTrayPostID = reactionTrayPostID == post.id ? nil : post.id
                                }
                            },
                            onHideReactions: {
                                withAnimation(.spring(response: 0.30, dampingFraction: 0.85)) {
                                    reactionTrayPostID = nil
                                }
                            }
                        )
                        .scaleEffect(index == 0 ? 1.0 : index == 1 ? 0.97 : 0.94)
                        .offset(y: index == 0 ? 0 : index == 1 ? 16 : 30)
                        .padding(8)
                        .zIndex(Double(3 - index))
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .frame(maxHeight: .infinity)
    }

    private var bottomSection: some View {
        VStack(spacing: 12) {
            if let topPost = appState.posts.first, reactionTrayPostID == topPost.id {
                AHReactionTray(emojis: hotbar) { emoji in
                    appState.sendReaction(emoji: emoji, to: topPost)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                Text("Swipe up on the top card to open reactions.")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.60))
                    .padding(.vertical, 6)
            }

            HStack(spacing: 8) {
                AHMiniStat(title: "\(appState.posts.count)", subtitle: "Left")
                AHMiniStat(title: appState.averageRatingText, subtitle: "Your avg")
                AHMiniStat(title: appState.averageRoundsText, subtitle: "Rounds")
            }

            Button {
                withAnimation(.spring(response: 0.30, dampingFraction: 0.85)) {
                    reactionTrayPostID = nil
                }
                appState.resetDeck()
            } label: {
                AHBottomPill(title: "Shuffle", active: true)
            }
            .buttonStyle(.plain)
        }
    }
}

struct SwipeCardView: View {
    @EnvironmentObject private var appState: AppState

    let post: AHPost
    let isTopCard: Bool
    let revealSignal: UUID
    let reactionsVisible: Bool
    let onRemove: () -> Void
    let onRevealReactions: () -> Void
    let onHideReactions: () -> Void

    @State private var dragOffset: CGSize = .zero
    @State private var revealTitle = false
    @State private var animatePeekLine = false

    private var shouldBlurTitle: Bool {
        let blurEnabled = appState.currentUser?.blurTitlesEnabled ?? true
        return blurEnabled && post.hidesTitle && !revealTitle
    }

    private var topReactions: [(key: String, value: Int)] {
        Array(post.reactionCounts.sorted { $0.value > $1.value }.prefix(3))
    }

    var body: some View {
        let rotation = Double(dragOffset.width / 20)

        return ZStack {
            LinearGradient(
                colors: post.gradient,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            LinearGradient(
                colors: [.white.opacity(0.08), .black.opacity(0.06), .black.opacity(0.20)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 14) {
                topRow
                titleArea
                metaArea
                peekArea
            }
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.32), radius: 25, y: 12)
        .offset(x: dragOffset.width, y: dragOffset.height)
        .rotationEffect(.degrees(isTopCard ? rotation : 0))
        .gesture(isTopCard ? dragGesture : nil)
        .onChange(of: revealSignal) { _ in
            guard isTopCard else { return }
            revealForMoment()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                animatePeekLine = true
            }
        }
    }

    private var topRow: some View {
        HStack(alignment: .top) {
            HStack(spacing: 10) {
                AHAvatarPreview(
                    symbol: post.authorAvatarSymbol,
                    theme: post.authorAvatarTheme,
                    size: 36
                )

                Text(post.author)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(post.isAnonymous ? .black.opacity(0.22) : .white.opacity(0.16))
                    .clipShape(Capsule())
            }

            Spacer()

            AHRatingBox(rating: post.rating)
        }
        .foregroundStyle(.white)
    }

    private var titleArea: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(post.title)
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineSpacing(-2)
                .blur(radius: shouldBlurTitle ? 10 : 0)

            Text(post.descriptionText)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var metaArea: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                AHMetaChip(text: post.position)
                AHMetaChip(text: "\(post.durationMinutes)m")
                AHMetaChip(text: "\(post.roundsCount) rounds")
            }

            if let linkedPostTitle = post.linkedPostTitle, !linkedPostTitle.isEmpty {
                AHMetaChip(text: "Linked: \(linkedPostTitle)")
            }

            if let collaboratorHandle = post.collaboratorHandle, !collaboratorHandle.isEmpty {
                AHMetaChip(text: "Collab: \(collaboratorHandle)")
            }

            if !topReactions.isEmpty {
                HStack(spacing: 8) {
                    ForEach(topReactions, id: \.key) { item in
                        AHMetaChip(text: "\(item.key) \(item.value)")
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var peekArea: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 8)

            Capsule()
                .fill(.white.opacity(animatePeekLine ? 0.85 : 0.35))
                .frame(width: animatePeekLine ? 96 : 68, height: 6)
                .shadow(color: .white.opacity(0.22), radius: 10)
                .contentShape(Rectangle())
                .onLongPressGesture(minimumDuration: 0.15, pressing: { pressing in
                    withAnimation(.easeInOut(duration: 0.18)) {
                        revealTitle = pressing
                    }
                }, perform: { })
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private func revealForMoment() {
        withAnimation(.easeInOut(duration: 0.18)) {
            revealTitle = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeInOut(duration: 0.18)) {
                revealTitle = false
            }
        }
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation
            }
            .onEnded { value in
                if abs(value.translation.height) > abs(value.translation.width), value.translation.height < -80 {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                        dragOffset = .zero
                    }
                    onRevealReactions()
                    return
                }

                if reactionsVisible && value.translation.height > 80 {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                        dragOffset = .zero
                    }
                    onHideReactions()
                    return
                }

                if abs(value.translation.width) > 120 {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.85)) {
                        dragOffset.width = value.translation.width > 0 ? 500 : -500
                    }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        onRemove()
                    }
                } else {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.75)) {
                        dragOffset = .zero
                    }
                }
            }
    }
}

struct AHReactionTray: View {
    let emojis: [String]
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(emojis, id: \.self) { emoji in
                    AHReactionTrayButton(emoji: emoji) {
                        onSelect(emoji)
                    }
                }
            }
            .padding(.horizontal, 2)
        }
        .padding(12)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        )
    }
}

struct ReactionParticle: Identifiable {
    let id = UUID()
    let emoji: String
    let x: CGFloat
    let y: CGFloat
}

struct AHReactionTrayButton: View {
    let emoji: String
    let action: () -> Void

    @State private var burst = false
    @State private var particles: [ReactionParticle] = []

    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Text(particle.emoji)
                    .font(.system(size: 14))
                    .scaleEffect(burst ? 0.7 : 0.2)
                    .offset(x: burst ? particle.x : 0, y: burst ? particle.y : 0)
                    .opacity(burst ? 0 : 1)
            }

            Button {
                particles = [
                    ReactionParticle(emoji: emoji, x: -18, y: -22),
                    ReactionParticle(emoji: emoji, x: 0, y: -30),
                    ReactionParticle(emoji: emoji, x: 18, y: -22),
                    ReactionParticle(emoji: emoji, x: -22, y: -4),
                    ReactionParticle(emoji: emoji, x: 22, y: -4)
                ]

                withAnimation(.spring(response: 0.22, dampingFraction: 0.42)) {
                    burst = true
                }

                action()

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
                    withAnimation(.easeOut(duration: 0.18)) {
                        burst = false
                    }
                    particles = []
                }
            } label: {
                Text(emoji)
                    .font(.system(size: 28))
                    .scaleEffect(burst ? 1.28 : 1.0)
                    .offset(y: burst ? -8 : 0)
                    .frame(width: 52, height: 52)
                    .background(.white.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .frame(width: 60, height: 64)
    }
}

struct AHRatingBox: View {
    @EnvironmentObject private var appState: AppState
    let rating: Int

    private var ratingEmoji: String {
        appState.currentUser?.ratingEmoji ?? "🍆"
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<5, id: \.self) { index in
                Text(index < rating ? ratingEmoji : "◌")
                    .font(.system(size: 15))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.white.opacity(0.16))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct AHMetaChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.white.opacity(0.14))
            .clipShape(Capsule())
    }
}

struct AHMiniStat: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.white)

            Text(subtitle)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.65))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct AHBottomPill: View {
    let title: String
    let active: Bool

    var body: some View {
        Text(title)
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundStyle(active ? .white : .white.opacity(0.68))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                Capsule()
                    .fill(active ? .white.opacity(0.12) : .white.opacity(0.04))
            )
    }
}

struct AHBackground: View {
    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.03, blue: 0.05)
                .ignoresSafeArea()

            RadialGradient(
                colors: [Color.pink.opacity(0.24), .clear],
                center: .topLeading,
                startRadius: 20,
                endRadius: 300
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [Color.blue.opacity(0.18), .clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 320
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [Color.purple.opacity(0.14), .clear],
                center: .bottom,
                startRadius: 20,
                endRadius: 320
            )
            .ignoresSafeArea()
        }
    }
}

