import SwiftUI
import Combine
import Foundation

enum AppTab: Hashable {
    case deck
    case create
    case profile
}

enum AvatarTheme: String, CaseIterable, Identifiable, Codable {
    case pink
    case blue
    case gold
    case violet

    var id: String { rawValue }

    var colors: [Color] {
        switch self {
        case .pink:
            return [
                Color(red: 1.00, green: 0.54, blue: 0.72),
                Color(red: 0.76, green: 0.30, blue: 0.88)
            ]
        case .blue:
            return [
                Color(red: 0.42, green: 0.72, blue: 1.00),
                Color(red: 0.25, green: 0.42, blue: 0.95)
            ]
        case .gold:
            return [
                Color(red: 1.00, green: 0.84, blue: 0.46),
                Color(red: 1.00, green: 0.56, blue: 0.34)
            ]
        case .violet:
            return [
                Color(red: 0.72, green: 0.58, blue: 1.00),
                Color(red: 0.36, green: 0.24, blue: 0.88)
            ]
        }
    }
}

struct PositionSlice: Identifiable {
    let id = UUID()
    let title: String
    let percentage: Double
    let color: Color
}

struct AHAccount: Identifiable, Equatable {
    let id = UUID()
    var username: String
    var handle: String
    var bio: String
    var isAnonymous: Bool
    var avatarSymbol: String
    var avatarTheme: AvatarTheme
    var followerCount: Int
}

struct AHNotification: Identifiable {
    let id = UUID()
    var recipientHandle: String
    var emoji: String
    var message: String
    var createdAt: Date
}

struct AppUser: Identifiable, Equatable {
    let id = UUID()
    var username: String
    var handle: String
    var bio: String
    var isAnonymous: Bool
    var avatarSymbol: String
    var avatarTheme: AvatarTheme
    var blurTitlesEnabled: Bool
    var ratingEmoji: String
    var reactionHotbar: [String]
    var followingHandles: Set<String>
    var followerCount: Int
}

final class AppState: ObservableObject {
    @Published var currentUser: AppUser? = nil
    @Published var selectedTab: AppTab = .deck
    @Published var allPosts: [AHPost]
    @Published var posts: [AHPost]
    @Published var revealSignal = UUID()
    @Published var accounts: [AHAccount]
    @Published var notifications: [AHNotification] = []

    init() {
        let seed = AHPost.sample
        allPosts = seed
        posts = seed.shuffled()
        accounts = [
            AHAccount(
                username: "Midnight Muse",
                handle: "@midnightmuse",
                bio: "Soft chaos and strong opinions.",
                isAnonymous: false,
                avatarSymbol: "moon.fill",
                avatarTheme: .violet,
                followerCount: 312
            ),
            AHAccount(
                username: "Velvet Note",
                handle: "@velvetnote",
                bio: "Romantic in theory, messy in practice.",
                isAnonymous: false,
                avatarSymbol: "heart.fill",
                avatarTheme: .pink,
                followerCount: 184
            ),
            AHAccount(
                username: "Glass Hour",
                handle: "@glasshour",
                bio: "Late nights, worse plans.",
                isAnonymous: false,
                avatarSymbol: "sparkles",
                avatarTheme: .blue,
                followerCount: 226
            ),
            AHAccount(
                username: "Blue Flame",
                handle: "@blueflame",
                bio: "Fast replies, slower exits.",
                isAnonymous: false,
                avatarSymbol: "flame.fill",
                avatarTheme: .gold,
                followerCount: 97
            ),
            AHAccount(
                username: "Shadow Guest",
                handle: "@shadowguest",
                bio: "You didn't hear it from me.",
                isAnonymous: true,
                avatarSymbol: "theatermasks.fill",
                avatarTheme: .violet,
                followerCount: 142
            )
        ]
    }

    var currentUserPosts: [AHPost] {
        guard let currentUser else { return [] }
        return allPosts.filter { $0.authorHandle == currentUser.handle }
    }

    var currentUserNotifications: [AHNotification] {
        guard let currentUser else { return [] }
        return notifications
            .filter { $0.recipientHandle == currentUser.handle }
            .sorted { $0.createdAt > $1.createdAt }
    }

    var averageRatingText: String {
        let mine = currentUserPosts
        guard !mine.isEmpty else { return "0.0" }
        let avg = Double(mine.map(\.rating).reduce(0, +)) / Double(mine.count)
        return String(format: "%.1f", avg)
    }

    var averageDurationText: String {
        let mine = currentUserPosts
        guard !mine.isEmpty else { return "0m" }
        let avg = Double(mine.map(\.durationMinutes).reduce(0, +)) / Double(mine.count)
        return "\(Int(avg.rounded()))m"
    }

    var averageRoundsText: String {
        let mine = currentUserPosts
        guard !mine.isEmpty else { return "0.0" }
        let avg = Double(mine.map(\.roundsCount).reduce(0, +)) / Double(mine.count)
        return String(format: "%.1f", avg)
    }

    var topPositionText: String {
        positionBreakdown.first?.title ?? "None"
    }

    var positionBreakdown: [PositionSlice] {
        let mine = currentUserPosts
        guard !mine.isEmpty else { return [] }

        let grouped = Dictionary(grouping: mine, by: \.position)
        let sorted = grouped.sorted { $0.value.count > $1.value.count }
        let palette: [Color] = [.pink, .purple, .blue, .orange, .green]
        let total = Double(mine.count)

        return sorted.enumerated().map { index, item in
            PositionSlice(
                title: item.key,
                percentage: Double(item.value.count) / total,
                color: palette[index % palette.count]
            )
        }
    }

    func logIn(username: String) {
        let clean = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = clean.isEmpty ? "LateGuest" : clean
        let handleText = "@\(finalName.lowercased().replacingOccurrences(of: " ", with: ""))"

        let existing = accounts.first(where: { $0.handle == handleText })

        currentUser = AppUser(
            username: existing?.username ?? finalName,
            handle: existing?.handle ?? handleText,
            bio: existing?.bio ?? "Browsing after dark.",
            isAnonymous: existing?.isAnonymous ?? false,
            avatarSymbol: existing?.avatarSymbol ?? "person.fill",
            avatarTheme: existing?.avatarTheme ?? .pink,
            blurTitlesEnabled: true,
            ratingEmoji: "🍆",
            reactionHotbar: ["😍", "😂", "🔥", "😳", "🙈", "💀"],
            followingHandles: [],
            followerCount: existing?.followerCount ?? 18
        )

        syncCurrentUserToAccounts()
    }

    func signUp(username: String, handle: String, isAnonymous: Bool) {
        let cleanName = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanHandle = handle.trimmingCharacters(in: .whitespacesAndNewlines)

        let finalName = cleanName.isEmpty ? "AfterHoursUser" : cleanName
        let finalHandle = cleanHandle.isEmpty
            ? finalName.lowercased().replacingOccurrences(of: " ", with: "")
            : cleanHandle.replacingOccurrences(of: "@", with: "")

        currentUser = AppUser(
            username: isAnonymous ? "Anonymous" : finalName,
            handle: isAnonymous ? "@shadowmode" : "@\(finalHandle)",
            bio: isAnonymous ? "Staying in the shadows." : "New here, pretending to be mysterious.",
            isAnonymous: isAnonymous,
            avatarSymbol: isAnonymous ? "theatermasks.fill" : "person.fill",
            avatarTheme: isAnonymous ? .violet : .pink,
            blurTitlesEnabled: true,
            ratingEmoji: "🍆",
            reactionHotbar: ["😍", "😂", "🔥", "😳", "🙈", "💀"],
            followingHandles: [],
            followerCount: isAnonymous ? 0 : 8
        )

        syncCurrentUserToAccounts()
    }

    func continueAnonymous() {
        currentUser = AppUser(
            username: "Anonymous",
            handle: "@shadowmode",
            bio: "Staying in the shadows.",
            isAnonymous: true,
            avatarSymbol: "theatermasks.fill",
            avatarTheme: .violet,
            blurTitlesEnabled: true,
            ratingEmoji: "🍆",
            reactionHotbar: ["😍", "😂", "🔥", "😳", "🙈", "💀"],
            followingHandles: [],
            followerCount: 0
        )
    }

    func updateProfile(
        username: String,
        handle: String,
        bio: String,
        avatarSymbol: String,
        avatarTheme: AvatarTheme,
        blurTitlesEnabled: Bool,
        ratingEmoji: String,
        reactionHotbar: [String]
    ) {
        guard var user = currentUser else { return }

        let oldHandle = user.handle
        let cleanName = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanHandle = handle.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanBio = bio.trimmingCharacters(in: .whitespacesAndNewlines)

        if user.isAnonymous {
            user.username = "Anonymous"
            user.handle = "@shadowmode"
            user.avatarSymbol = "theatermasks.fill"
        } else {
            if !cleanName.isEmpty {
                user.username = cleanName
            }
            if !cleanHandle.isEmpty {
                user.handle = "@\(cleanHandle.replacingOccurrences(of: "@", with: ""))"
            }
            user.avatarSymbol = avatarSymbol
        }

        if !cleanBio.isEmpty {
            user.bio = cleanBio
        }

        user.avatarTheme = avatarTheme
        user.blurTitlesEnabled = blurTitlesEnabled
        user.ratingEmoji = ratingEmoji
        user.reactionHotbar = reactionHotbar.isEmpty ? ["😍", "😂", "🔥", "😳", "🙈", "💀"] : reactionHotbar

        currentUser = user
        propagateProfileChanges(from: oldHandle, to: user)
        syncCurrentUserToAccounts()
    }

    func logout() {
        currentUser = nil
        selectedTab = .deck
    }

    func removeTopCard() {
        guard !posts.isEmpty else { return }
        posts.removeFirst()
    }

    func resetDeck() {
        posts = allPosts.shuffled()
    }

    func peekTopCard() {
        revealSignal = UUID()
    }

    func searchAccounts(query: String) -> [AHAccount] {
        let clean = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let filtered = accounts.filter { account in
            account.handle != currentUser?.handle &&
            (
                clean.isEmpty ||
                account.username.lowercased().contains(clean) ||
                account.handle.lowercased().contains(clean)
            )
        }

        return filtered.sorted { $0.followerCount > $1.followerCount }
    }

    func isFollowing(_ account: AHAccount) -> Bool {
        currentUser?.followingHandles.contains(account.handle) ?? false
    }

    func toggleFollow(_ account: AHAccount) {
        guard var user = currentUser else { return }
        guard let index = accounts.firstIndex(where: { $0.handle == account.handle }) else { return }

        if user.followingHandles.contains(account.handle) {
            user.followingHandles.remove(account.handle)
            accounts[index].followerCount = max(0, accounts[index].followerCount - 1)
        } else {
            user.followingHandles.insert(account.handle)
            accounts[index].followerCount += 1
        }

        currentUser = user
    }

    func sendReaction(emoji: String, to post: AHPost) {
        updatePost(post.id) { item in
            item.reactionCounts[emoji, default: 0] += 1
        }

        notifications.insert(
            AHNotification(
                recipientHandle: post.authorHandle,
                emoji: emoji,
                message: "\(currentUser?.handle ?? "@someone") reacted \(emoji) to your post",
                createdAt: Date()
            ),
            at: 0
        )
    }

    func addPost(
        title: String,
        descriptionText: String,
        rating: Int,
        position: String,
        durationMinutes: Int,
        roundsCount: Int,
        linkedPostTitle: String,
        collaboratorHandle: String,
        anonymous: Bool,
        hideTitle: Bool
    ) {
        guard let currentUser else { return }

        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanDescription = descriptionText.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPosition = position.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanLinkedPost = linkedPostTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanCollaborator = collaboratorHandle.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalAnonymous = anonymous || currentUser.isAnonymous

        let newPost = AHPost(
            author: finalAnonymous ? "Anonymous" : currentUser.handle,
            authorHandle: currentUser.handle,
            authorAvatarSymbol: finalAnonymous ? "theatermasks.fill" : currentUser.avatarSymbol,
            authorAvatarTheme: finalAnonymous ? .violet : currentUser.avatarTheme,
            isAnonymous: finalAnonymous,
            rating: min(max(rating, 1), 5),
            title: cleanTitle.isEmpty ? "Untitled confession" : cleanTitle,
            descriptionText: cleanDescription.isEmpty ? "No extra details. Just vibes." : cleanDescription,
            position: cleanPosition.isEmpty ? "Other" : cleanPosition,
            durationMinutes: max(durationMinutes, 1),
            roundsCount: max(roundsCount, 1),
            linkedPostTitle: cleanLinkedPost.isEmpty ? nil : cleanLinkedPost,
            collaboratorHandle: cleanCollaborator.isEmpty ? nil : cleanCollaborator,
            reactionCounts: ["😍": 0, "😂": 0, "🔥": 0],
            gradient: AvatarTheme.allCases.randomElement()?.colors ?? AvatarTheme.pink.colors,
            hidesTitle: hideTitle
        )

        allPosts.insert(newPost, at: 0)
        posts.insert(newPost, at: 0)
        selectedTab = .deck
    }

    private func updatePost(_ id: UUID, transform: (inout AHPost) -> Void) {
        if let index = allPosts.firstIndex(where: { $0.id == id }) {
            transform(&allPosts[index])
        }
        if let index = posts.firstIndex(where: { $0.id == id }) {
            transform(&posts[index])
        }
    }

    private func propagateProfileChanges(from oldHandle: String, to user: AppUser) {
        allPosts = allPosts.map { post in
            var item = post
            if item.authorHandle == oldHandle {
                item.authorHandle = user.handle
                if !item.isAnonymous {
                    item.author = user.handle
                    item.authorAvatarSymbol = user.avatarSymbol
                    item.authorAvatarTheme = user.avatarTheme
                }
            }
            if item.collaboratorHandle == oldHandle {
                item.collaboratorHandle = user.handle
            }
            return item
        }

        posts = posts.map { post in
            var item = post
            if item.authorHandle == oldHandle {
                item.authorHandle = user.handle
                if !item.isAnonymous {
                    item.author = user.handle
                    item.authorAvatarSymbol = user.avatarSymbol
                    item.authorAvatarTheme = user.avatarTheme
                }
            }
            if item.collaboratorHandle == oldHandle {
                item.collaboratorHandle = user.handle
            }
            return item
        }

        notifications = notifications.map { notification in
            var item = notification
            if item.recipientHandle == oldHandle {
                item.recipientHandle = user.handle
            }
            return item
        }

        accounts.removeAll { $0.handle == oldHandle && $0.handle != user.handle }
    }

    private func syncCurrentUserToAccounts() {
        guard let user = currentUser, !user.isAnonymous else { return }

        let account = AHAccount(
            username: user.username,
            handle: user.handle,
            bio: user.bio,
            isAnonymous: false,
            avatarSymbol: user.avatarSymbol,
            avatarTheme: user.avatarTheme,
            followerCount: user.followerCount
        )

        if let index = accounts.firstIndex(where: { $0.handle == user.handle }) {
            accounts[index] = account
        } else {
            accounts.insert(account, at: 0)
        }
    }
}

