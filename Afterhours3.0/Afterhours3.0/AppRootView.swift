import SwiftUI

struct AppRootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Group {
            if appState.currentUser == nil {
                AuthView()
            } else {
                MainTabView()
            }
        }
    }
}

struct AuthView: View {
    @EnvironmentObject private var appState: AppState

    @State private var isSignUp = true
    @State private var username = ""
    @State private var handle = ""
    @State private var password = ""
    @State private var anonymousOnSignup = false

    var body: some View {
        ZStack {
            AHBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    Spacer(minLength: 30)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("AFTERHOURS")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.76))

                        Text(isSignUp ? "Sign up" : "Log in")
                            .font(.system(size: 42, weight: .black, design: .rounded))
                            .foregroundStyle(.white)

                        Text("Create an account, come back later, or stay anonymous and browse.")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.80))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    GlassCard {
                        VStack(spacing: 16) {
                            Picker("", selection: $isSignUp) {
                                Text("Sign up").tag(true)
                                Text("Log in").tag(false)
                            }
                            .pickerStyle(.segmented)

                            AHInputField(title: "Username", text: $username)

                            if isSignUp {
                                AHInputField(title: "Handle", text: $handle)
                            }

                            AHInputField(title: "Password", text: $password, secure: true)

                            if isSignUp {
                                Toggle(isOn: $anonymousOnSignup) {
                                    Text("Stay in the shadows")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white)
                                }
                                .tint(.pink)
                            }
                        }
                    }

                    Button {
                        if isSignUp {
                            appState.signUp(
                                username: username,
                                handle: handle,
                                isAnonymous: anonymousOnSignup
                            )
                        } else {
                            appState.logIn(username: username)
                        }
                    } label: {
                        Text(isSignUp ? "Create account" : "Log in")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [.pink.opacity(0.95), .purple.opacity(0.88)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Button {
                        appState.continueAnonymous()
                    } label: {
                        Text("Stay anonymous")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(.white.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Spacer(minLength: 30)
                }
                .padding(18)
            }
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            SwipeDeckView()
                .tag(AppTab.deck)
                .tabItem {
                    Label("Deck", systemImage: "square.stack.3d.up.fill")
                }

            CreatePostView()
                .tag(AppTab.create)
                .tabItem {
                    Label("Create", systemImage: "plus.app.fill")
                }

            ProfileView()
                .tag(AppTab.profile)
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle.fill")
                }
        }
        .tint(.pink)
    }
}

struct CreatePostView: View {
    @EnvironmentObject private var appState: AppState

    @State private var title = ""
    @State private var descriptionText = ""
    @State private var rating = 3
    @State private var position = "Missionary"
    @State private var customPosition = ""
    @State private var durationMinutes = 20
    @State private var roundsCount = 2
    @State private var linkedPostTitle = ""
    @State private var collaboratorHandle = ""
    @State private var anonymous = false
    @State private var hideTitle = true

    private let positions = [
        "Missionary",
        "Doggy",
        "Cowgirl",
        "Spooning",
        "Standing",
        "Other"
    ]

    private var collaboratorResults: [AHAccount] {
        Array(
            appState.searchAccounts(query: collaboratorHandle)
                .filter { $0.handle != appState.currentUser?.handle }
                .prefix(5)
        )
    }

    var body: some View {
        ZStack {
            AHBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("CREATE")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.64))

                        Text("Spill the tea")
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .foregroundStyle(.white)

                        Text("Write the post, rate it, add the stats, then send it into the deck.")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.72))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    GlassCard {
                        VStack(spacing: 14) {
                            AHInputField(title: "Title", text: $title)
                            AHTextEditorCard(title: "Description", text: $descriptionText)
                        }
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("How was it? Be honest.")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)

                            AHEggplantRatingPicker(rating: $rating)

                            Text("\(rating)/5")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.72))
                        }
                    }

                    GlassCard {
                        VStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Position")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.78))

                                Picker("Position", selection: $position) {
                                    ForEach(positions, id: \.self) { item in
                                        Text(item).tag(item)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(14)
                                .background(.black.opacity(0.20))
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(.white.opacity(0.08), lineWidth: 1)
                                )

                                if position == "Other" {
                                    AHInputField(title: "Custom position", text: $customPosition)
                                        .transition(.move(edge: .top).combined(with: .opacity))
                                }
                            }

                            AHStepperCard(
                                title: "Usual duration",
                                valueText: "\(durationMinutes) minutes"
                            ) {
                                if durationMinutes > 1 { durationMinutes -= 1 }
                            } increment: {
                                durationMinutes += 1
                            }

                            AHStepperCard(
                                title: "How many rounds",
                                valueText: "\(roundsCount) rounds"
                            ) {
                                if roundsCount > 1 { roundsCount -= 1 }
                            } increment: {
                                roundsCount += 1
                            }
                        }
                    }

                    GlassCard {
                        VStack(spacing: 14) {
                            AHInputField(title: "Link to another post", text: $linkedPostTitle)

                            VStack(alignment: .leading, spacing: 8) {
                                AHInputField(title: "Invite collaborator", text: $collaboratorHandle)

                                if !collaboratorHandle.isEmpty && !collaboratorResults.isEmpty {
                                    VStack(spacing: 8) {
                                        ForEach(collaboratorResults) { account in
                                            Button {
                                                withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                                    collaboratorHandle = account.handle
                                                }
                                            } label: {
                                                HStack(spacing: 10) {
                                                    AHAvatarPreview(
                                                        symbol: account.avatarSymbol,
                                                        theme: account.avatarTheme,
                                                        size: 34
                                                    )

                                                    VStack(alignment: .leading, spacing: 2) {
                                                        Text(account.username)
                                                            .font(.system(size: 14, weight: .bold, design: .rounded))
                                                            .foregroundStyle(.white)

                                                        Text(account.handle)
                                                            .font(.system(size: 12, weight: .medium, design: .rounded))
                                                            .foregroundStyle(.white.opacity(0.68))
                                                    }

                                                    Spacer()
                                                }
                                                .padding(12)
                                                .background(.white.opacity(0.06))
                                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .transition(.move(edge: .top).combined(with: .opacity))
                                }
                            }
                        }
                    }

                    GlassCard {
                        VStack(spacing: 14) {
                            Toggle(isOn: $anonymous) {
                                Text("Post anonymously")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                            }
                            .tint(.pink)

                            Toggle(isOn: $hideTitle) {
                                Text("Keep title blurred in the deck")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                            }
                            .tint(.pink)
                        }
                    }

                    Button {
                        appState.addPost(
                            title: title,
                            descriptionText: descriptionText,
                            rating: rating,
                            position: position == "Other" ? customPosition : position,
                            durationMinutes: durationMinutes,
                            roundsCount: roundsCount,
                            linkedPostTitle: linkedPostTitle,
                            collaboratorHandle: collaboratorHandle,
                            anonymous: anonymous,
                            hideTitle: hideTitle
                        )

                        title = ""
                        descriptionText = ""
                        rating = 3
                        position = "Missionary"
                        customPosition = ""
                        durationMinutes = 20
                        roundsCount = 2
                        linkedPostTitle = ""
                        collaboratorHandle = ""
                        anonymous = false
                        hideTitle = true
                    } label: {
                        Text("Post now")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [.pink.opacity(0.95), .purple.opacity(0.88)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(18)
            }
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showSettings = false
    @State private var searchQuery = ""

    private var accountResults: [AHAccount] {
        appState.searchAccounts(query: searchQuery)
    }

    var body: some View {
        ZStack {
            AHBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    Spacer(minLength: 12)

                    if let user = appState.currentUser {
                        AHAvatarPreview(
                            symbol: user.avatarSymbol,
                            theme: user.avatarTheme,
                            size: 108
                        )

                        Text(user.username)
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundStyle(.white)

                        Text(user.handle)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.7))

                        Text(user.bio)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.78))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)

                        HStack(spacing: 10) {
                            AHMiniStat(title: "\(appState.currentUserPosts.count)", subtitle: "Posts")
                            AHMiniStat(title: "\(user.followerCount)", subtitle: "Followers")
                            AHMiniStat(title: "\(user.followingHandles.count)", subtitle: "Following")
                        }

                        GlassCard {
                            VStack(spacing: 16) {
                                AHPositionDonutChart(slices: appState.positionBreakdown)

                                VStack(spacing: 8) {
                                    Text("Most common position: \(appState.topPositionText)")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white)

                                    ForEach(Array(appState.positionBreakdown.prefix(4))) { slice in
                                        AHPositionLegendRow(slice: slice)
                                    }
                                }
                            }
                        }

                        HStack(spacing: 10) {
                            AHMiniStat(title: appState.averageRatingText, subtitle: "Avg rating")
                            AHMiniStat(title: appState.averageRoundsText, subtitle: "Avg rounds")
                            AHMiniStat(title: appState.averageDurationText, subtitle: "Duration")
                        }

                        GlassCard {
                            VStack(spacing: 12) {
                                Text("Find accounts")
                                    .font(.system(size: 15, weight: .black, design: .rounded))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                AHInputField(title: "Search accounts", text: $searchQuery)

                                ForEach(Array(accountResults.prefix(6))) { account in
                                    AHSearchAccountRow(
                                        account: account,
                                        isFollowing: appState.isFollowing(account)
                                    ) {
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                                            appState.toggleFollow(account)
                                        }
                                    }
                                }
                            }
                        }

                        if !appState.currentUserNotifications.isEmpty {
                            GlassCard {
                                VStack(spacing: 12) {
                                    Text("Notifications")
                                        .font(.system(size: 15, weight: .black, design: .rounded))
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity, alignment: .leading)

                                    ForEach(Array(appState.currentUserNotifications.prefix(5))) { notification in
                                        AHNotificationRow(notification: notification)
                                    }
                                }
                            }
                        }

                        Button {
                            showSettings = true
                        } label: {
                            Text("Edit profile & settings")
                                .font(.system(size: 15, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(.white.opacity(0.10))
                                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        }
                        .buttonStyle(.plain)

                        Button {
                            appState.logout()
                        } label: {
                            Text("Log out")
                                .font(.system(size: 15, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(.white.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer(minLength: 20)
                }
                .padding(18)
            }
        }
        .sheet(isPresented: $showSettings) {
            ProfileSettingsView()
                .environmentObject(appState)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}

struct ProfileSettingsView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var username = ""
    @State private var handle = ""
    @State private var bio = ""
    @State private var avatarSymbol = "person.fill"
    @State private var avatarTheme: AvatarTheme = .pink
    @State private var blurTitlesEnabled = true
    @State private var ratingEmoji = "🍆"
    @State private var reactionHotbar: [String] = []

    private let avatarSymbols = [
        "person.fill",
        "flame.fill",
        "moon.fill",
        "heart.fill",
        "sparkles",
        "bolt.fill"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AHBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        if let user = appState.currentUser {
                            GlassCard {
                                VStack(spacing: 16) {
                                    AHAvatarPreview(
                                        symbol: user.isAnonymous ? "theatermasks.fill" : avatarSymbol,
                                        theme: avatarTheme,
                                        size: 96
                                    )

                                    if user.isAnonymous {
                                        Text("Anonymous accounts keep the mask icon.")
                                            .font(.system(size: 13, weight: .bold, design: .rounded))
                                            .foregroundStyle(.white.opacity(0.72))
                                    } else {
                                        AHAvatarPicker(
                                            selectedSymbol: $avatarSymbol,
                                            selectedTheme: $avatarTheme,
                                            symbols: avatarSymbols
                                        )
                                    }
                                }
                            }
                        }

                        GlassCard {
                            VStack(spacing: 14) {
                                AHInputField(title: "Username", text: $username)
                                AHInputField(title: "Handle", text: $handle)
                                AHTextEditorCard(title: "Bio", text: $bio)
                            }
                        }

                        GlassCard {
                            Toggle(isOn: $blurTitlesEnabled) {
                                Text("Blur titles in the deck until you peek")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                            }
                            .tint(.pink)
                        }

                        GlassCard {
                            VStack(spacing: 14) {
                                Text("Rating emoji")
                                    .font(.system(size: 15, weight: .black, design: .rounded))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                HStack(spacing: 12) {
                                    Button {
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.70)) {
                                            ratingEmoji = "🍆"
                                        }
                                    } label: {
                                        Text("🍆")
                                            .font(.system(size: 28))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 14)
                                            .background(ratingEmoji == "🍆" ? .white.opacity(0.16) : .white.opacity(0.06))
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.70)) {
                                            ratingEmoji = "🍑"
                                        }
                                    } label: {
                                        Text("🍑")
                                            .font(.system(size: 28))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 14)
                                            .background(ratingEmoji == "🍑" ? .white.opacity(0.16) : .white.opacity(0.06))
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        GlassCard {
                            AHReactionHotbarEditor(hotbar: $reactionHotbar)
                        }

                        Button {
                            appState.updateProfile(
                                username: username,
                                handle: handle,
                                bio: bio,
                                avatarSymbol: avatarSymbol,
                                avatarTheme: avatarTheme,
                                blurTitlesEnabled: blurTitlesEnabled,
                                ratingEmoji: ratingEmoji,
                                reactionHotbar: reactionHotbar
                            )
                            dismiss()
                        } label: {
                            Text("Save settings")
                                .font(.system(size: 16, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [.pink.opacity(0.95), .purple.opacity(0.88)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
            .onAppear {
                guard let user = appState.currentUser else { return }
                username = user.username
                handle = user.handle
                bio = user.bio
                avatarSymbol = user.avatarSymbol
                avatarTheme = user.avatarTheme
                blurTitlesEnabled = user.blurTitlesEnabled
                ratingEmoji = user.ratingEmoji
                reactionHotbar = user.reactionHotbar
            }
        }
    }
}

struct GlassCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack {
            content
        }
        .padding(16)
        .background(.white.opacity(0.10))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

struct AHInputField: View {
    let title: String
    @Binding var text: String
    var secure: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.78))

            Group {
                if secure {
                    SecureField("Enter \(title.lowercased())", text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } else {
                    TextField("Enter \(title.lowercased())", text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .font(.system(size: 15, weight: .medium, design: .rounded))
            .foregroundStyle(.white)
            .padding(14)
            .background(.black.opacity(0.20))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            )
        }
    }
}

struct AHTextEditorCard: View {
    let title: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.78))

            TextEditor(text: $text)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 120)
                .foregroundColor(.white)
                .padding(10)
                .background(.black.opacity(0.20))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(.white.opacity(0.08), lineWidth: 1)
                )
        }
    }
}

struct AHEggplantRatingPicker: View {
    @EnvironmentObject private var appState: AppState
    @Binding var rating: Int

    private var ratingEmoji: String {
        appState.currentUser?.ratingEmoji ?? "🍆"
    }

    var body: some View {
        HStack(spacing: 14) {
            ForEach(1...5, id: \.self) { value in
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) {
                        rating = value
                    }
                } label: {
                    Text(ratingEmoji)
                        .font(.system(size: 30))
                        .opacity(value <= rating ? 1 : 0.22)
                        .scaleEffect(value == rating ? 1.18 : 1.0)
                        .shadow(color: .white.opacity(value <= rating ? 0.12 : 0), radius: 8)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AHStepperCard: View {
    let title: String
    let valueText: String
    let decrement: () -> Void
    let increment: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.78))

            HStack {
                Button(action: decrement) {
                    Image(systemName: "minus")
                        .font(.system(size: 14, weight: .black))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)

                Spacer()

                Text(valueText)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Spacer()

                Button(action: increment) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .black))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(14)
            .background(.black.opacity(0.20))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            )
        }
    }
}

struct AHAvatarPreview: View {
    let symbol: String
    let theme: AvatarTheme
    var size: CGFloat = 88

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: theme.colors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)

            Image(systemName: symbol)
                .font(.system(size: size * 0.34, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

struct AHAvatarPicker: View {
    @Binding var selectedSymbol: String
    @Binding var selectedTheme: AvatarTheme
    let symbols: [String]

    private let columns = [
        GridItem(.adaptive(minimum: 58), spacing: 10)
    ]

    var body: some View {
        VStack(spacing: 14) {
            Text("Profile picture")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.82))
                .frame(maxWidth: .infinity, alignment: .leading)

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(symbols, id: \.self) { symbol in
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.70)) {
                            selectedSymbol = symbol
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(.white.opacity(selectedSymbol == symbol ? 0.14 : 0.06))

                            Image(systemName: symbol)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(.white)
                        }
                        .frame(height: 54)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 10) {
                ForEach(AvatarTheme.allCases) { theme in
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.70)) {
                            selectedTheme = theme
                        }
                    } label: {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: theme.colors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 34, height: 34)
                            .overlay(
                                Circle()
                                    .stroke(.white.opacity(selectedTheme == theme ? 0.9 : 0.15), lineWidth: 2)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct AHReactionHotbarEditor: View {
    @Binding var hotbar: [String]

    private let catalog = [
        "😍", "😂", "🔥", "😳", "🙈", "💀",
        "🥵", "🤭", "😭", "😵‍💫", "👏", "🤯",
        "😘", "😬", "😈", "🫠", "🥲", "🖤"
    ]

    private let columns = [
        GridItem(.adaptive(minimum: 48), spacing: 10)
    ]

    var body: some View {
        VStack(spacing: 14) {
            Text("Reaction hotbar")
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("Pick up to 6 emojis for the swipe-up tray.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.72))
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                ForEach(hotbar, id: \.self) { emoji in
                    Text(emoji)
                        .font(.system(size: 24))
                        .frame(width: 42, height: 42)
                        .background(.white.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(catalog, id: \.self) { emoji in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.70)) {
                            toggle(emoji)
                        }
                    } label: {
                        Text(emoji)
                            .font(.system(size: 24))
                            .frame(width: 48, height: 48)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(hotbar.contains(emoji) ? .white.opacity(0.16) : .white.opacity(0.05))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func toggle(_ emoji: String) {
        if hotbar.contains(emoji) {
            hotbar.removeAll { $0 == emoji }
        } else if hotbar.count < 6 {
            hotbar.append(emoji)
        }
    }
}

struct AHSearchAccountRow: View {
    let account: AHAccount
    let isFollowing: Bool
    let action: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            AHAvatarPreview(
                symbol: account.avatarSymbol,
                theme: account.avatarTheme,
                size: 40
            )

            VStack(alignment: .leading, spacing: 2) {
                Text(account.username)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("\(account.handle) · \(account.followerCount) followers")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.66))
            }

            Spacer()

            Button(action: action) {
                Text(isFollowing ? "Following" : "Follow")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(isFollowing ? .white.opacity(0.10) : .pink.opacity(0.75))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct AHNotificationRow: View {
    let notification: AHNotification

    var body: some View {
        HStack(spacing: 10) {
            Text(notification.emoji)
                .font(.system(size: 24))
                .frame(width: 42, height: 42)
                .background(.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            Text(notification.message)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct AHPositionDonutChart: View {
    let slices: [PositionSlice]

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.08), lineWidth: 18)
                .frame(width: 170, height: 170)

            ForEach(Array(slices.enumerated()), id: \.offset) { index, slice in
                Circle()
                    .trim(from: start(for: index), to: end(for: index))
                    .stroke(
                        slice.color,
                        style: StrokeStyle(lineWidth: 18, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 170, height: 170)
            }

            VStack(spacing: 4) {
                Text("Top")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.70))

                Text(slices.first?.title ?? "None")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 18)
            }
        }
    }

    private func start(for index: Int) -> CGFloat {
        CGFloat(slices.prefix(index).reduce(0) { $0 + $1.percentage })
    }

    private func end(for index: Int) -> CGFloat {
        CGFloat(slices.prefix(index + 1).reduce(0) { $0 + $1.percentage })
    }
}

struct AHPositionLegendRow: View {
    let slice: PositionSlice

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(slice.color)
                .frame(width: 10, height: 10)

            Text(slice.title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Spacer()

            Text("\(Int((slice.percentage * 100).rounded()))%")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.76))
        }
    }
}

