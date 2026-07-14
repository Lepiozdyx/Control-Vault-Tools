import SwiftUI
import SwiftData
import PhotosUI

// MARK: - Model

@Model
final class ProfileModel {
    var id = UUID()
    var name: String
    var about: String
    var photo: Data?

    init(
        name: String = "Workshop Master",
        about: String = "Manage your workshop, track projects and keep your tools under control.",
        photo: Data? = nil
    ) {
        self.name = name
        self.about = about
        self.photo = photo
    }
}

// MARK: - Tabs

enum AppTab: Int, CaseIterable, Identifiable {
    case home, projects, tools, stats, profile

    var id: Int { rawValue }

    var assetNameSelected: String {
        switch self {
        case .home:     return "tab1-s"
        case .projects: return "tab2-s"
        case .tools:    return "tab3-s"
        case .stats:    return "tab4-s"
        case .profile:  return ""
        }
    }

    var assetNameDeselected: String {
        switch self {
        case .home:     return "tab1-d"
        case .projects: return "tab2-d"
        case .tools:    return "tab3-d"
        case .stats:    return "tab4-d"
        case .profile:  return ""
        }
    }

    var title: String {
        switch self {
        case .home:     return "Home"
        case .projects: return "Projects"
        case .tools:    return "Tools"
        case .stats:    return "Statistics"
        case .profile:  return "Profile"
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @State private var selected: AppTab = .home

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selected {
                case .home:
                    MainScreen(onShowAllProjects: { selected = .projects })
                case .projects:
                    ProjectsScreen()
                case .tools:
                    ToolScreen()
                case .stats:
                    StatScreen()
                case .profile:
                    ProfileScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            CustomTabBar(selected: $selected)
        }
    }
}

// MARK: - Tab Bar

struct CustomTabBar: View {
    @Binding var selected: AppTab

    private var barHeight: CGFloat { 58.fitH }
    private var iconSize: CGFloat { 26.fitW }
    private var indicatorWidth: CGFloat { 26.fitW }
    private var indicatorHeight: CGFloat { 3.fitH }
    private var verticalSpacing: CGFloat { 5.fitH }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                tabButton(for: tab)
            }
        }
        .frame(height: barHeight)
        .frame(maxWidth: .infinity)
        .background(Color.black.ignoresSafeArea(edges: .bottom))
        .overlay(
            Divider()
                .background(Color(white: 0.12)),
            alignment: .top
        )
    }

    private func tabButton(for tab: AppTab) -> some View {
        Button {
            withAnimation(.interactiveSpring(response: 0.28, dampingFraction: 0.78)) {
                selected = tab
            }
        } label: {
            VStack(spacing: verticalSpacing) {
                Rectangle()
                    .fill(Color.orange)
                    .frame(width: indicatorWidth, height: indicatorHeight)
                    .cornerRadius(indicatorHeight / 2)
                    .opacity(selected == tab ? 1 : 0)

                if tab == .profile {
                    Image(systemName: selected == tab ? "person.fill" : "person")
                        .font(.system(size: iconSize, weight: .regular))
                        .foregroundStyle(selected == tab ? Color.orange : Color(white: 0.6))
                        .frame(width: iconSize, height: iconSize)
                } else if selected == tab {
                    Image(tab.assetNameSelected)
                        .resizable()
                        .renderingMode(.original)
                        .scaledToFit()
                        .frame(width: iconSize, height: iconSize)
                } else {
                    Image(tab.assetNameDeselected)
                        .resizable()
                        .renderingMode(.original)
                        .scaledToFit()
                        .frame(width: iconSize, height: iconSize)
                }

                Text(tab.title)
                    .font(.system(size: 11.fitW))
                    .foregroundColor(selected == tab ? .orange : Color(white: 0.7))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6.fitH)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

import SwiftUI
import SwiftData
import PhotosUI

// MARK: - Profile Screen

struct ProfileScreen: View {

    private let context = AppDataContainer.shared.mainContext

    @State private var profile: ProfileModel?
    @State private var showEdit = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22.fitH) {

                Text("Profile")
                    .font(.system(size: 34, weight: .regular, design: .monospaced))
                    .foregroundStyle(.white)

                Text("Your workshop identity and personal info")
                    .font(.system(size: 17.fitW))
                    .foregroundStyle(.white.opacity(0.55))

                if let profile {
                    Button {
                        showEdit = true
                    } label: {
                        profileCard(profile)
                    }
                    .buttonStyle(.plain)

                    infoBlock(profile)
                }
            }
            .padding(.horizontal, 22.fitW)
            .padding(.top, 16)

            Spacer(minLength: 130.fitH)
        }
        .background(AppBackground())
        .scrollIndicators(.hidden)
        .onAppear {
            setupProfileIfNeeded()
        }
        .sheet(isPresented: $showEdit) {
            if let profile {
                EditProfileScreen(profile: profile) {
                    self.profile = profile
                }
                .presentationDragIndicator(.visible)
            }
        }
    }

    private func profileCard(_ profile: ProfileModel) -> some View {
        VStack(alignment: .leading, spacing: 18.fitH) {
            HStack(spacing: 16.fitW) {
                profileImage(profile.photo, size: 76.fitW)

                VStack(alignment: .leading, spacing: 6.fitH) {
                    Text(profile.name.isEmpty ? "Workshop Master" : profile.name)
                        .font(.system(size: 25.fitW, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Text(profile.about.isEmpty ? "No description yet" : profile.about)
                        .font(.system(size: 15.fitW))
                        .foregroundStyle(.white.opacity(0.6))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 16.fitW, weight: .semibold))
                    .foregroundStyle(.orange)
            }

            HStack {
                Image(systemName: "pencil.circle.fill")
                    .font(.system(size: 18.fitW))
                    .foregroundStyle(.orange)

                Text("Tap to edit profile")
                    .font(.system(size: 14.fitW, weight: .medium))
                    .foregroundStyle(.orange)
            }
        }
        .padding(18.fitW)
        .background(Color.black.opacity(0.48))
        .clipShape(RoundedRectangle(cornerRadius: 24.fitW))
        .overlay {
            RoundedRectangle(cornerRadius: 24.fitW)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        }
    }

    private func infoBlock(_ profile: ProfileModel) -> some View {
        VStack(alignment: .leading, spacing: 14.fitH) {
            Text("Account")
                .font(.system(size: 22.fitW, weight: .bold))
                .foregroundStyle(.white)

            VStack(spacing: 12.fitH) {
                profileInfoRow(
                    icon: "person.fill",
                    title: "Name",
                    value: profile.name.isEmpty ? "Workshop Master" : profile.name
                )

                profileInfoRow(
                    icon: "text.alignleft",
                    title: "Description",
                    value: profile.about.isEmpty ? "No description yet" : profile.about
                )
            }
        }
    }

    private func profileInfoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 14.fitW) {
            Image(systemName: icon)
                .font(.system(size: 18.fitW, weight: .semibold))
                .foregroundStyle(.orange)
                .frame(width: 44.fitW, height: 44.fitW)
                .background(Color.orange.opacity(0.16))
                .clipShape(RoundedRectangle(cornerRadius: 12.fitW))

            VStack(alignment: .leading, spacing: 3.fitH) {
                Text(title)
                    .font(.system(size: 13.fitW))
                    .foregroundStyle(.white.opacity(0.45))

                Text(value)
                    .font(.system(size: 15.fitW, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .lineLimit(2)
            }

            Spacer()
        }
        .padding(14.fitW)
        .background(Color.black.opacity(0.42))
        .clipShape(RoundedRectangle(cornerRadius: 18.fitW))
    }

    private func setupProfileIfNeeded() {
        do {
            let descriptor = FetchDescriptor<ProfileModel>()
            let profiles = try context.fetch(descriptor)

            if let existing = profiles.first {
                profile = existing
            } else {
                let newProfile = ProfileModel()
                context.insert(newProfile)
                try context.save()
                profile = newProfile
            }
        } catch {
            print("Failed to fetch profile: \(error)")
        }
    }
}

// MARK: - Edit Profile

struct EditProfileScreen: View {

    @Environment(\.dismiss) private var dismiss

    private let context = AppDataContainer.shared.mainContext

    @Bindable var profile: ProfileModel

    var onSave: (() -> Void)? = nil

    @State private var name = ""
    @State private var about = ""
    @State private var selectedPhoto: PhotosPickerItem?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20.fitH) {

                navBar

                photoPicker

                VStack(alignment: .leading, spacing: 14.fitH) {
                    Text("Profile information")
                        .font(.system(size: 22.fitW, weight: .bold))
                        .foregroundStyle(.white)

                    ProfileTextField(
                        title: "Name",
                        placeholder: "Workshop Master",
                        text: $name
                    )

                    ProfileTextEditor(
                        title: "Description",
                        placeholder: "Write something about yourself...",
                        text: $about
                    )
                }

                Button {
                    save()
                } label: {
                    Text("Save Profile")
                        .font(.system(size: 17.fitW, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54.fitH)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color.orange,
                                    Color(red: 1.0, green: 0.25, blue: 0.1)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16.fitW))
                }
                .padding(.top, 8.fitH)
            }
            .padding(.horizontal, 22.fitW)
            .padding(.top, 24.fitH)

            Spacer(minLength: 50.fitH)
        }
        .hideKeyboardOnTap()
        .background(AppBackground())
        .scrollIndicators(.hidden)
        .onAppear {
            name = profile.name
            about = profile.about
        }
        .onChange(of: selectedPhoto) { _, item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self) else { return }

                profile.photo = data

                do {
                    try context.save()
                    onSave?()
                } catch {
                    print("Failed to save photo: \(error)")
                }
            }
        }
    }

    private var navBar: some View {
        HStack(spacing: 16.fitW) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18.fitW, weight: .bold))
                    .foregroundStyle(.white)
            }

            Text("Edit Profile")
                .font(.system(size: 24.fitW, weight: .bold))
                .foregroundStyle(.white)

            Spacer()
        }
    }

    private var photoPicker: some View {
        VStack(spacing: 12.fitH) {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                ZStack(alignment: .bottomTrailing) {
                    profileImage(profile.photo, size: 122.fitW)

                    Image(systemName: "camera.fill")
                        .font(.system(size: 17.fitW, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 42.fitW, height: 42.fitW)
                        .background(Color.orange)
                        .clipShape(Circle())
                        .overlay {
                            Circle()
                                .stroke(Color.black, lineWidth: 3)
                        }
                }
            }
            .buttonStyle(.plain)

            Text("Change profile picture")
                .font(.system(size: 15.fitW, weight: .semibold))
                .foregroundStyle(.orange)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14.fitH)
    }

    private func save() {
        profile.name = name
        profile.about = about

        do {
            try context.save()
            onSave?()
            dismiss()
        } catch {
            print("Failed to save profile: \(error)")
        }
    }
}

// MARK: - Components

private func profileImage(_ data: Data?, size: CGFloat) -> some View {
    Group {
        if let data,
           let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.18))

                Image(systemName: "person.fill")
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(.orange)
            }
        }
    }
    .frame(width: size, height: size)
    .clipShape(Circle())
    .overlay {
        Circle()
            .stroke(Color.orange, lineWidth: 3)
    }
}

struct ProfileTextField: View {

    let title: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8.fitH) {
            Text(title)
                .font(.system(size: 15.fitW, weight: .medium))
                .foregroundStyle(.white.opacity(0.55))

            TextField(placeholder, text: $text)
                .font(.system(size: 16.fitW))
                .foregroundStyle(.white)
                .tint(.orange)
                .padding(.horizontal, 16.fitW)
                .frame(height: 54.fitH)
                .background(Color.black.opacity(0.42))
                .clipShape(RoundedRectangle(cornerRadius: 16.fitW))
                .overlay {
                    RoundedRectangle(cornerRadius: 16.fitW)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                }
                .keyboardDismissToolbar()
        }
    }
}

struct ProfileTextEditor: View {

    let title: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8.fitH) {
            Text(title)
                .font(.system(size: 15.fitW, weight: .medium))
                .foregroundStyle(.white.opacity(0.55))

            ZStack(alignment: .topLeading) {
                TextEditor(text: $text)
                    .font(.system(size: 16.fitW))
                    .foregroundStyle(.white)
                    .tint(.orange)
                    .scrollContentBackground(.hidden)
                    .padding(12.fitW)

                if text.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 16.fitW))
                        .foregroundStyle(.white.opacity(0.35))
                        .padding(.horizontal, 17.fitW)
                        .padding(.vertical, 18.fitH)
                }
            }
            .frame(height: 118.fitH)
            .background(Color.black.opacity(0.42))
            .clipShape(RoundedRectangle(cornerRadius: 16.fitW))
            .overlay {
                RoundedRectangle(cornerRadius: 16.fitW)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            }
            .keyboardDismissToolbar()
        }
    }
}

struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color.black,
                Color(red: 0.24, green: 0.06, blue: 0.03),
                Color(red: 0.05, green: 0.02, blue: 0.01)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
