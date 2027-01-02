import SwiftUI

struct ResourcesPage: View {
    let onNavigate: (AppPage) -> Void
    private let resources: [(String, String, AppPage)] = [
        ("UI kit essentials", "Core patterns and everyday interface components.", .components),
        ("Design foundations", "Color, spacing, typography, and layout.", .tokens),
        ("Interactive playground", "Customize a component and copy its code.", .playground)
    ]

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Learn & build", title: "Resources", subtitle: "Jump into a practical guide or explore a working example.")
            ForEach(Array(resources.enumerated()), id: \.offset) { entry in
                let resource = entry.element
                SurfaceCard {
                    Text(resource.0).font(.headline)
                    Text(resource.1).foregroundStyle(.secondary)
                    Button("Open \(resource.2.title) →") { onNavigate(resource.2) }
                        .buttonStyle(.borderedProminent)
                }
            }
        }
    }
}

struct ProfilePage: View {
    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Workspace", title: "Profile", subtitle: "A preview of your design studio profile.")
            SurfaceCard {
                Label("Design Studio", systemImage: "person.crop.circle.fill")
                    .font(.title2.weight(.bold))
                Text("Free workspace").foregroundStyle(.secondary)
                Divider()
                LabeledContent("Plan", value: "Free")
                LabeledContent("Design system", value: "68% complete")
                LabeledContent("Status", value: "Active")
            }
        }
    }
}

enum DemoFormMode: Equatable {
    case signup, signin, contact, feedback

    var title: String {
        switch self {
        case .signup: return "Create your account"
        case .signin: return "Welcome back"
        case .contact: return "Contact us"
        case .feedback: return "Share feedback"
        }
    }

    var explanation: String {
        switch self {
        case .signup, .signin: return "Authentication is not connected in this preview."
        case .contact: return "This preview does not send messages."
        case .feedback: return "Your feedback stays on this device and is not submitted."
        }
    }

    var action: String {
        switch self {
        case .signup: return "Create account"
        case .signin: return "Sign in"
        case .contact: return "Send message"
        case .feedback: return "Send feedback"
        }
    }
}

struct DemoFormPage: View {
    let mode: DemoFormMode
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var showNotice = false

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Page preview", title: mode.title, subtitle: mode.explanation)
            SurfaceCard {
                if mode == .signup || mode == .contact {
                    TextField("Full name", text: $name).textFieldStyle(.roundedBorder)
                }
                if mode != .feedback {
                    TextField("Email address", text: $email).textFieldStyle(.roundedBorder)
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        #endif
                }
                if mode == .signup || mode == .signin {
                    SecureField("Password", text: $message).textFieldStyle(.roundedBorder)
                } else {
                    TextField(mode == .feedback ? "What could be better?" : "Message", text: $message, axis: .vertical)
                        .lineLimit(4...8)
                        .textFieldStyle(.roundedBorder)
                }
                Button(mode.action) { showNotice = true }
                    .buttonStyle(.borderedProminent)
                Text("Preview only · no information is sent or stored.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .alert("Preview submitted", isPresented: $showNotice) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(mode.explanation)
            }
        }
    }
}

struct BlogPage: View {
    private let posts = [
        ("3D UI component library", "Depth, perspective, and motion—without losing clarity.", "DESIGN"),
        ("The everyday essentials", "A practical foundation for consistent product interfaces.", "SYSTEMS"),
        ("A thoughtful color system", "Build a palette that works across states and surfaces.", "FOUNDATIONS")
    ]

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Studio journal", title: "Ideas for better interfaces", subtitle: "Notes and inspiration from the Design System Studio team.")
            ForEach(Array(posts.enumerated()), id: \.offset) { entry in
                let post = entry.element
                SurfaceCard {
                    Text(post.2).font(.caption2.weight(.bold)).tracking(1.2).foregroundStyle(Color(hex: "#32288C"))
                    Text(post.0).font(.title3.weight(.bold))
                    Text(post.1).foregroundStyle(.secondary)
                    Button("Read article") {}
                        .buttonStyle(.bordered)
                }
            }

            private struct ChatMessage: Identifiable {
                let id = UUID()
                let text: String
                let isUser: Bool
            }

            struct SupportChatView: View {
                @Environment(\.dismiss) private var dismiss
                @State private var draft = ""
                @State private var messages = [
                    ChatMessage(text: "Hi! What can we help you with in Design System Studio?", isUser: false)
                ]

                var body: some View {
                    NavigationStack {
                        VStack(spacing: 0) {
                            ScrollView {
                                VStack(alignment: .leading, spacing: 12) {
                                    ForEach(messages) { message in
                                        Text(message.text)
                                            .font(.subheadline)
                                            .padding(12)
                                            .foregroundStyle(message.isUser ? .white : Color(hex: "#344054"))
                                            .background(
                                                message.isUser ? Color(hex: "#32288C") : Color(hex: "#F5F6F2"),
                                                in: RoundedRectangle(cornerRadius: 14)
                                            )
                                            .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
                                    }
                                }
                                .padding()
                            }
                            HStack(spacing: 10) {
                                TextField("Write a message", text: $draft)
                                    .textFieldStyle(.roundedBorder)
                                    .onSubmit(sendMessage)
                                Button(action: sendMessage) {
                                    Image(systemName: "paperplane.fill")
                                }
                                .buttonStyle(.borderedProminent)
                                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                                .accessibilityLabel("Send message")
                            }
                            .padding()
                        }
                        .navigationTitle("Studio support")
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") { dismiss() }
                            }
                        }
                        .safeAreaInset(edge: .bottom) {
                            Text("Chat preview · no live agent connected")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity)
                                .padding(.bottom, 8)
                        }
                    }
                    .frame(minWidth: 340, minHeight: 400)
                }

                private func sendMessage() {
                    let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !text.isEmpty else { return }
                    messages.append(ChatMessage(text: text, isUser: true))
                    draft = ""
                    messages.append(ChatMessage(
                        text: "Thanks for reaching out. This demo chat is not connected to a live support agent yet.",
                        isUser: false
                    ))
                }
            }
        }
    }
}
