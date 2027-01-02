import SwiftUI

struct ContentView: View {
    @State private var selectedPage: AppPage? = .overview
    @State private var showSupport = false

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedPage) {
                navigationSection("Workspace")
                navigationSection("Build")
                navigationSection("Pages")
            }
            .listStyle(.sidebar)
            .navigationTitle("Design System")
            .navigationSplitViewColumnWidth(min: 210, ideal: 250, max: 320)
        } detail: {
            NavigationStack {
                PageContent(page: selectedPage ?? .overview) { page in
                    selectedPage = page
                }
                .navigationTitle((selectedPage ?? .overview).title)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showSupport = true
                        } label: {
                            Label("Support", systemImage: "bubble.left.and.bubble.right")
                        }
                    }
                }
                .sheet(isPresented: $showSupport) {
                    SupportChatView()
                }
                #if os(macOS)
                .frame(minWidth: 720, minHeight: 520)
                #endif
            }
        }
        .tint(Color(hex: "#32288C"))
        .preferredColorScheme(.light)
    }

    @ViewBuilder
    private func navigationSection(_ title: String) -> some View {
        Section(title) {
            ForEach(AppPage.allCases.filter { $0.group == title }) { page in
                Label(page.title, systemImage: page.symbol)
                    .tag(page)
            }
        }
    }
}

struct PageContent: View {
    let page: AppPage
    let onNavigate: (AppPage) -> Void

    @ViewBuilder
    var body: some View {
        switch page {
        case .overview:
            OverviewPage(onNavigate: onNavigate)
        case .components:
            ComponentsPage()
        case .errors:
            ErrorStatesPage()
        case .icons:
            IconLibraryPage()
        case .effects:
            EffectsPage()
        case .tokens:
            TokensPage()
        case .colors:
            ColorLibraryPage()
        case .shadows:
            ShadowsPage()
        case .breakpoints:
            BreakpointsPage()
        case .grid:
            GridSystemPage()
        case .playground:
            PlaygroundPage()
        case .gradients:
            GradientsPage()
        case .resources:
            ResourcesPage(onNavigate: onNavigate)
        case .profile:
            ProfilePage()
        case .signup:
            DemoFormPage(mode: .signup)
        case .signin:
            DemoFormPage(mode: .signin)
        case .blog:
            BlogPage()
        case .contact:
            DemoFormPage(mode: .contact)
        case .feedback:
            DemoFormPage(mode: .feedback)
        }
    }
}

struct PageHeader: View {
    let eyebrow: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(eyebrow.uppercased())
                .font(.caption2.weight(.bold))
                .tracking(1.4)
                .foregroundStyle(Color(hex: "#32288C"))
            Text(title)
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Color(hex: "#111827"))
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 8)
    }
}

struct SurfaceCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color(hex: "#E9EBE6"), lineWidth: 1)
        }
    }
}

struct CopyButton: View {
    let value: String
    @State private var copied = false

    var body: some View {
        Button {
            Clipboard.copy(value)
            copied = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                copied = false
            }
        } label: {
            Label(copied ? "Copied" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                .font(.caption.weight(.semibold))
        }
        .buttonStyle(.bordered)
        .accessibilityLabel(copied ? "Copied to clipboard" : "Copy to clipboard")
    }
}

struct PageScroll<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                content
            }
            .padding(24)
            .frame(maxWidth: 1280, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(Color(hex: "#F6F7F2"))
    }
}
