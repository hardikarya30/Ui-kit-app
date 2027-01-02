import SwiftUI

struct OverviewPage: View {
    let onNavigate: (AppPage) -> Void

    private let stats = [
        ("25", "Components", "square.stack.3d.up", AppPage.components),
        ("10", "Color tokens", "paintpalette", AppPage.colors),
        ("7", "Breakpoints", "rectangle.arrowtriangle.2.outward", AppPage.breakpoints)
    ]

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Monday, October 23, 2026", title: "Your design system, in one place.", subtitle: "Explore reusable components, tokens, and interaction patterns for your next product.")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 190), spacing: 14)], spacing: 14) {
                ForEach(Array(stats.enumerated()), id: \.offset) { entry in
                    let item = entry.element
                    Button { onNavigate(item.3) } label: {
                        SurfaceCard {
                            Label(item.1, systemImage: item.2)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(item.0)
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .foregroundStyle(Color(hex: "#111827"))
                            Text("Explore →")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color(hex: "#32288C"))
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            SurfaceCard {
                Text("Getting started").font(.title3.weight(.bold))
                Text("Your design system is taking shape. Browse the component library, copy examples, or customize a button in the live playground.")
                    .foregroundStyle(.secondary)
                ProgressView(value: 0.68) {
                    HStack {
                        Text("Workspace setup")
                        Spacer()
                        Text("68%")
                    }
                    .font(.caption.weight(.medium))
                }
                .tint(Color(hex: "#C6F36B"))
            }
            SurfaceCard {
                Text("Quick access").font(.title3.weight(.bold))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 10)], spacing: 10) {
                    ForEach([AppPage.components, .playground, .tokens, .effects], id: \.self) { page in
                        Button { onNavigate(page) } label: {
                            Label(page.title, systemImage: page.symbol)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
        }
    }
}

struct ComponentsPage: View {
    @State private var category = "All"
    @State private var query = ""

    private let categories = ["All", "Actions", "Forms", "Feedback", "Surfaces"]
    private var filtered: [DesignComponent] {
        DesignSystem.components.filter { item in
            (category == "All" || item.category == category) &&
            (query.isEmpty || "\(item.name) \(item.description) \(item.category)".localizedCaseInsensitiveContains(query))
        }
    }

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "UI library", title: "Components", subtitle: "A practical collection of reusable interface patterns. Copy examples or browse by category.")
            TextField("Search components", text: $query)
                .textFieldStyle(.roundedBorder)
            Picker("Category", selection: $category) {
                ForEach(categories, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            Text("\(filtered.count) components")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 270), spacing: 14)], spacing: 14) {
                ForEach(filtered) { item in
                    SurfaceCard {
                        HStack {
                            Text(item.name).font(.headline)
                            Spacer()
                            Text(item.tag)
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(Color(hex: "#F0F2EC"), in: Capsule())
                        }
                        Text(item.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        ComponentPreview(kind: item.preview)
                            .frame(maxWidth: .infinity, minHeight: 78)
                            .padding(12)
                            .background(Color(hex: "#F5F6F2"), in: RoundedRectangle(cornerRadius: 12))
                        Text(item.category.uppercased())
                            .font(.caption2.weight(.bold))
                            .tracking(1)
                            .foregroundStyle(.secondary)
                        CopyButton(value: item.code)
                    }
                }
            }
        }
    }
}

struct ComponentPreview: View {
    let kind: PreviewKind

    var body: some View {
        Group {
            switch kind {
            case .button:
                Button("Get started  →") {}
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .foregroundStyle(.white)
                    .background(Color(hex: "#111827"), in: RoundedRectangle(cornerRadius: 9))
            case .input:
                VStack(alignment: .leading, spacing: 5) {
                    Text("Email address").font(.caption2.weight(.semibold))
                    Text("name@example.com").font(.caption).foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(.white, in: RoundedRectangle(cornerRadius: 8))
            case .badges:
                HStack {
                    badge("Active", color: Color(hex: "#C6F36B"))
                    badge("Pending", color: Color(hex: "#F3B74F"))
                    badge("Draft", color: Color(hex: "#E5E7EB"))
                }
            case .profile:
                Label("Alex Morgan · Product designer", systemImage: "person.crop.circle.fill")
                    .font(.caption.weight(.semibold))
            case .toggle:
                Toggle("Notifications", isOn: .constant(true))
                    .font(.caption.weight(.semibold))
                    .tint(Color(hex: "#32288C"))
                    .fixedSize()
            case .metric:
                VStack(alignment: .leading) {
                    Text("Monthly revenue").font(.caption2).foregroundStyle(.secondary)
                    Text("$24,680").font(.title2.weight(.bold))
                    Text("↗ 12.8% vs last month").font(.caption2).foregroundStyle(.green)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            case .error:
                Label("Save failed — try again in a moment.", systemImage: "exclamationmark.circle.fill")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func badge(_ label: String, color: Color) -> some View {
        Text(label).font(.caption2.weight(.bold))
            .padding(.horizontal, 9).padding(.vertical, 5)
            .background(color, in: Capsule())
    }
}

struct ErrorStatesPage: View {
    private let states: [(String, String, Color, String)] = [
        ("Save failed", "Try again in a moment.", .red, "xmark.octagon.fill"),
        ("Connection lost", "Your changes are saved locally.", Color(hex: "#B7791F"), "wifi.slash"),
        ("Access restricted", "Contact your workspace admin.", Color(hex: "#6B46C1"), "lock.fill")
    ]

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Feedback patterns", title: "Error states", subtitle: "Helpful, calm messages that explain what happened and what to do next.")
            ForEach(Array(states.enumerated()), id: \.offset) { entry in
                let state = entry.element
                SurfaceCard {
                    Label(state.0, systemImage: state.3)
                        .font(.headline)
                        .foregroundStyle(state.2)
                    Text(state.1).foregroundStyle(.secondary)
                    Button("Try action") {}
                        .buttonStyle(.bordered)
                }
            }
        }
    }
}

struct IconLibraryPage: View {
    @State private var query = ""
    private let icons = ["house", "square.grid.2x2", "square.stack.3d.up", "person", "person.crop.circle", "bell", "gearshape", "magnifyingglass", "heart", "star", "checkmark", "plus", "arrow.right", "paperplane", "envelope", "calendar", "chart.bar", "folder", "doc.text", "lock", "sparkles", "cube.transparent", "paintpalette", "slider.horizontal.3", "exclamationmark.triangle", "info.circle", "questionmark.circle", "cloud", "globe", "bookmark", "tag", "creditcard", "cart", "camera", "mic", "play", "pause", "stop", "chevron.down", "ellipsis"]

    private var filtered: [String] {
        icons.filter { query.isEmpty || $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "SF Symbols", title: "Icon library", subtitle: "Search a curated set of native system symbols. Select Copy to copy a symbol name.")
            TextField("Search symbols", text: $query).textFieldStyle(.roundedBorder)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], spacing: 10) {
                ForEach(filtered, id: \.self) { symbol in
                    SurfaceCard {
                        Image(systemName: symbol)
                            .font(.system(size: 26))
                            .foregroundStyle(Color(hex: "#32288C"))
                            .frame(maxWidth: .infinity)
                        Text(symbol).font(.caption.monospaced()).lineLimit(1)
                        CopyButton(value: symbol).frame(maxWidth: .infinity)
                    }
                }
            }
            if filtered.isEmpty {
                ContentUnavailableView.search(text: query)
            }
        }
    }
}

struct TokensPage: View {
    private let spacing: [(String, CGFloat)] = [("space-1", 4), ("space-2", 8), ("space-3", 12), ("space-4", 16), ("space-6", 24), ("space-8", 32), ("space-12", 48)]

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Foundations", title: "Design tokens", subtitle: "A shared visual language for spacing, color, and type.")
            SurfaceCard {
                Text("Spacing scale").font(.title3.weight(.bold))
                ForEach(Array(spacing.enumerated()), id: \.offset) { entry in
                    let token = entry.element
                    HStack {
                        Text(token.0).font(.caption.monospaced())
                        Spacer()
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color(hex: "#C6F36B"))
                            .frame(width: token.1 * 2, height: 12)
                        Text("\(Int(token.1)) px").font(.caption).foregroundStyle(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { Clipboard.copy("\(token.0): \(Int(token.1))px") }
                }
            }
            SurfaceCard {
                Text("Type scale").font(.title3.weight(.bold))
                Text("Heading 1 · 32 / 700").font(.largeTitle.weight(.bold))
                Text("Heading 2 · 20 / 700").font(.title2.weight(.bold))
                Text("Body · 14 / 400").font(.body)
                Text("Eyebrow · 10 / 700").font(.caption2.weight(.bold)).tracking(1.2)
                CopyButton(value: "h1: 32px / 700\nh2: 20px / 700\nbody: 14px / 400\neyebrow: 10px / 700")
            }
        }
    }
}

struct ColorLibraryPage: View {
    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Foundations", title: "RGB colors", subtitle: "Select a swatch to copy its hex value.")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), spacing: 14)], spacing: 14) {
                ForEach(Array(DesignSystem.colors.enumerated()), id: \.offset) { entry in
                    let item = entry.element
                    Button { Clipboard.copy(item.hex) } label: {
                        SurfaceCard {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: item.hex))
                                .frame(height: 86)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                                }
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.name).font(.headline)
                                    Text(item.hex).font(.caption.monospaced()).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(item.group.uppercased()).font(.caption2.weight(.bold)).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            CopyButton(value: DesignSystem.colors.map { "--\($0.name.lowercased().replacingOccurrences(of: " ", with: "-")): \($0.hex);" }.joined(separator: "\n"))
        }
    }
}

struct ShadowsPage: View {
    private let shadows: [(String, CGFloat, CGFloat)] = [("Subtle", 2, 8), ("Soft", 8, 18), ("Elevated", 16, 36)]

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Foundations", title: "Shadow system", subtitle: "Use depth sparingly to clarify hierarchy.")
            ForEach(Array(shadows.enumerated()), id: \.offset) { entry in
                let item = entry.element
                SurfaceCard {
                    Text(item.0).font(.headline)
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.white)
                        .frame(height: 100)
                        .shadow(color: .black.opacity(0.12), radius: item.1, y: item.2 / 3)
                    CopyButton(value: "box-shadow: 0 \(Int(item.2 / 3))px \(Int(item.1))px rgba(17,24,39,.12);")
                }
            }
        }
    }
}

struct BreakpointsPage: View {
    private let points = [
        ("Small mobile", "320–374 px", "xs"), ("Standard mobile", "375–639 px", "sm"),
        ("Large mobile", "640–767 px", "md"), ("Tablet", "768–1023 px", "lg"),
        ("Small laptop", "1024–1279 px", "xl"), ("Desktop", "1280–1535 px", "2xl"),
        ("Large desktop", "1536 px+", "3xl")
    ]

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Responsive", title: "Breakpoints", subtitle: "A consistent set of viewport ranges for responsive layouts.")
            ForEach(Array(points.enumerated()), id: \.offset) { entry in
                let point = entry.element
                SurfaceCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(point.0).font(.headline)
                            Text(point.1).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(point.2).font(.caption.monospaced().weight(.bold))
                            .padding(8)
                            .background(Color(hex: "#F1F8E5"), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            CopyButton(value: "xs: 320px\nsm: 375px\nmd: 640px\nlg: 768px\nxl: 1024px\n2xl: 1280px\n3xl: 1536px")
        }
    }
}

struct GridSystemPage: View {
    @State private var columns = 8

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Layout", title: "Grid system", subtitle: "Explore a flexible column grid for responsive layouts.")
            SurfaceCard {
                Stepper("Columns: \(columns)", value: $columns, in: 4...12)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: columns), spacing: 5) {
                    ForEach(0..<columns, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(index.isMultiple(of: 2) ? Color(hex: "#C6F36B") : Color(hex: "#DCCBFA"))
                            .frame(height: 110)
                    }
                }
                CopyButton(value: "display: grid;\ngrid-template-columns: repeat(\(columns), minmax(0, 1fr));\ngap: 16px;")
            }
        }
    }
}
