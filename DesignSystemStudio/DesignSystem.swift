#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif
import SwiftUI

enum AppPage: String, CaseIterable, Identifiable, Hashable {
    case overview, components, errors, icons, effects
    case tokens, colors, shadows, breakpoints, grid, playground, gradients, resources
    case profile, signup, signin, blog, contact, feedback

    var id: Self { self }

    var title: String {
        switch self {
        case .overview: return "Overview"
        case .components: return "Components"
        case .errors: return "Error states"
        case .icons: return "Icon library"
        case .effects: return "3D effects"
        case .tokens: return "Design tokens"
        case .colors: return "RGB colors"
        case .shadows: return "Shadow system"
        case .breakpoints: return "Responsive"
        case .grid: return "Grid system"
        case .playground: return "Live playground"
        case .gradients: return "Mesh gradients"
        case .resources: return "Resources"
        case .profile: return "Profile"
        case .signup: return "Sign up"
        case .signin: return "Sign in"
        case .blog: return "Blog"
        case .contact: return "Contact us"
        case .feedback: return "Feedback"
        }
    }

    var symbol: String {
        switch self {
        case .overview: "square.grid.2x2"
        case .components: "square.stack.3d.up"
        case .errors: "exclamationmark.triangle"
        case .icons: "sparkle"
        case .effects: "cube.transparent"
        case .tokens: "circle.hexagongrid"
        case .colors: "paintpalette"
        case .shadows: "circle.lefthalf.filled"
        case .breakpoints: "rectangle.arrowtriangle.2.outward"
        case .grid: "square.grid.3x3"
        case .playground: "slider.horizontal.3"
        case .gradients: "circle.hexagongrid.fill"
        case .resources: "books.vertical"
        case .profile: "person.crop.circle"
        case .signup: "person.badge.plus"
        case .signin: "arrow.right.to.line"
        case .blog: "text.alignleft"
        case .contact: "envelope"
        case .feedback: "star"
        }
    }

    var group: String {
        switch self {
        case .overview, .components, .errors, .icons, .effects: return "Workspace"
        case .tokens, .colors, .shadows, .breakpoints, .grid, .playground, .gradients, .resources: return "Build"
        default: return "Pages"
        }
    }
}

struct DesignComponent: Identifiable {
    let name: String
    let category: String
    let tag: String
    let description: String
    let code: String
    let preview: PreviewKind

    var id: String { name }
}

enum PreviewKind {
    case button, input, badges, profile, toggle, metric, error
}

enum DesignSystem {
    static let colors: [(name: String, hex: String, group: String)] = [
        ("Studio Lime", "#C6F36B", "Accent"), ("Ink", "#111827", "Neutral"),
        ("Paper", "#F6F7F2", "Neutral"), ("Lavender", "#DCCBFA", "Accent"),
        ("Coral", "#FF8B76", "Accent"), ("Sky", "#A7D9F5", "Accent"),
        ("Success", "#41A878", "Status"), ("Warning", "#F3B74F", "Status"),
        ("Studio Purple", "#32288C", "Brand"), ("White", "#FFFFFF", "Surface")
    ]

    static let components: [DesignComponent] = [
        .init(name: "Buttons", category: "Actions", tag: "Core", description: "A button that gets things moving.", code: "<button class=\"rounded-lg bg-gray-900 px-4 py-2.5 text-sm font-semibold text-white\">Get started →</button>", preview: .button),
        .init(name: "Input fields", category: "Forms", tag: "Core", description: "Clear fields for thoughtful forms.", code: "<label>Email address</label>\n<input type=\"email\" placeholder=\"name@example.com\" />", preview: .input),
        .init(name: "Status badges", category: "Feedback", tag: "Popular", description: "The little details that add clarity.", code: "<span class=\"rounded-full bg-lime-100 px-3 py-1\">Active</span>", preview: .badges),
        .init(name: "Profile card", category: "Surfaces", tag: "New", description: "A people-first profile summary.", code: "<div class=\"profile-card\">Alex Morgan · Product designer</div>", preview: .profile),
        .init(name: "Toggle switch", category: "Forms", tag: "Core", description: "Simple, accessible state controls.", code: "<button role=\"switch\" aria-checked=\"true\">Notifications</button>", preview: .toggle),
        .init(name: "Metric card", category: "Surfaces", tag: "Popular", description: "A small moment for a big number.", code: "<div class=\"metric-card\">Monthly revenue · $24,680</div>", preview: .metric),
        .init(name: "Error message card", category: "Feedback", tag: "New", description: "Clear recovery messages for common failures.", code: "<div role=\"alert\"><strong>Save failed</strong><p>Please try again.</p></div>", preview: .error),
        .init(name: "Secondary button", category: "Actions", tag: "Core", description: "A quiet alternative for supporting actions.", code: "<button class=\"secondary\">Continue</button>", preview: .button),
        .init(name: "Outline button", category: "Actions", tag: "Core", description: "A lightweight action with a defined edge.", code: "<button class=\"outline\">Learn more</button>", preview: .button),
        .init(name: "Ghost button", category: "Actions", tag: "Core", description: "A low-emphasis action for secondary flows.", code: "<button class=\"ghost\">Cancel</button>", preview: .button),
        .init(name: "Destructive button", category: "Actions", tag: "Popular", description: "Use for actions that permanently remove data.", code: "<button class=\"destructive\">Delete item</button>", preview: .button),
        .init(name: "Text button", category: "Actions", tag: "Core", description: "An understated text-only action.", code: "<button class=\"text\">View details</button>", preview: .button),
        .init(name: "Icon button", category: "Actions", tag: "Core", description: "A compact action with a clear label.", code: "<button aria-label=\"Add item\">＋</button>", preview: .button),
        .init(name: "Floating action button", category: "Actions", tag: "New", description: "Keep the primary creation action within reach.", code: "<button class=\"fab\" aria-label=\"Create new\">＋</button>", preview: .button),
        .init(name: "Loading button", category: "Actions", tag: "State", description: "Show progress while an action is processing.", code: "<button disabled aria-busy=\"true\">Saving…</button>", preview: .button),
        .init(name: "Disabled button", category: "Actions", tag: "State", description: "Communicate when an action is unavailable.", code: "<button disabled>Unavailable</button>", preview: .button),
        .init(name: "Full-width button", category: "Actions", tag: "Core", description: "A prominent action that fills its container.", code: "<button class=\"w-full\">Create account</button>", preview: .button),
        .init(name: "Compact button", category: "Actions", tag: "Core", description: "A smaller button for dense toolbars.", code: "<button class=\"compact\">Apply</button>", preview: .button),
        .init(name: "Large button", category: "Actions", tag: "Core", description: "A larger target for high-priority actions.", code: "<button class=\"large\">Get started →</button>", preview: .button),
        .init(name: "Split button", category: "Actions", tag: "New", description: "Combine a primary action with related options.", code: "<div class=\"split\"><button>Save</button><button>More</button></div>", preview: .button),
        .init(name: "Segmented buttons", category: "Actions", tag: "New", description: "Group related choices into one compact control.", code: "<div role=\"group\"><button>Day</button><button>Week</button><button>Month</button></div>", preview: .button),
        .init(name: "Toggle button", category: "Actions", tag: "State", description: "A pressed state for selectable actions.", code: "<button aria-pressed=\"true\">Bold</button>", preview: .button),
        .init(name: "Social sign-in button", category: "Actions", tag: "Popular", description: "A familiar branded-style authentication action.", code: "<button>Continue with Google</button>", preview: .button),
        .init(name: "Avatar", category: "Surfaces", tag: "Core", description: "A compact identity marker for people and teams.", code: "<img class=\"avatar\" src=\"avatar.jpg\" alt=\"Profile\" />", preview: .profile),
        .init(name: "Notification banner", category: "Feedback", tag: "Core", description: "A concise message with a clear status.", code: "<div role=\"status\">Your changes are saved.</div>", preview: .badges)
    ]
}

extension Color {
    init(hex: String) {
        let digits = hex.filter { $0.isHexDigit }
        guard digits.count == 6, let value = UInt64(digits, radix: 16) else {
            self = .black
            return
        }
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}

enum Clipboard {
    static func copy(_ value: String) {
        #if canImport(UIKit)
        UIPasteboard.general.string = value
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
        #endif
    }
}
