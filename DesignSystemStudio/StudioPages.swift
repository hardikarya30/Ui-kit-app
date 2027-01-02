import SwiftUI

struct PlaygroundPage: View {
    @State private var label = "Get started"
    @State private var color = "#C6F36B"
    @State private var radius = 12.0
    @State private var fontSize = 14.0
    @State private var device = "Desktop"
    @State private var codeLanguage = "HTML"

    private let languages = ["HTML", "Tailwind CSS", "JavaScript"]
    private let devices = ["Mobile", "Tablet", "Desktop", "Mac"]

    private var code: String {
        switch codeLanguage {
        case "JavaScript":
            "const button = document.querySelector('#studio-button');\nbutton?.addEventListener('click', () => {\n  button.textContent = 'Thanks for clicking!';\n});"
        case "Tailwind CSS":
            "<button class=\"rounded-[\(Int(radius))px] bg-[\(color)] px-6 py-3 text-[\(Int(fontSize))px] font-bold\">\n  \(label) →\n</button>"
        default:
            "<button id=\"studio-button\" style=\"background:\(color); border-radius:\(Int(radius))px; font-size:\(Int(fontSize))px;\">\(label) →</button>"
        }
    }

    private var previewWidth: CGFloat {
        switch device {
        case "Mobile": 390
        case "Tablet": 700
        case "Mac": 2560
        default: .infinity
        }
    }

    private var previewCanvas: some View {
        ZStack {
            Color(hex: "#F5F6F2")
            Button("\(label.isEmpty ? "Get started" : label)  →") {}
                .font(.system(size: fontSize, weight: .bold))
                .foregroundStyle(Color(hex: "#111827"))
                .padding(.horizontal, 24).padding(.vertical, 12)
                .background(Color(hex: color), in: RoundedRectangle(cornerRadius: radius))
        }
    }

    private var controlsPanel: some View {
        SurfaceCard {
            Text("Controls").font(.title3.weight(.bold))
            TextField("Button label", text: $label).textFieldStyle(.roundedBorder)
            Text("Color").font(.caption.weight(.semibold))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 38))], spacing: 8) {
                ForEach(Array(DesignSystem.colors.enumerated()), id: \.offset) { entry in
                    let item = entry.element
                    Button { color = item.hex } label: {
                        Circle().fill(Color(hex: item.hex)).frame(width: 32, height: 32)
                            .overlay(Circle().stroke(color == item.hex ? .primary : .clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(item.name) \(item.hex)")
                }
            }
            VStack(alignment: .leading) {
                Text("Corner radius · \(Int(radius)) px")
                Slider(value: $radius, in: 0...32, step: 1)
            }
            VStack(alignment: .leading) {
                Text("Font size · \(Int(fontSize)) px")
                Slider(value: $fontSize, in: 10...24, step: 1)
            }
            Picker("Preview size", selection: $device) {
                ForEach(devices, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            if device == "Mac" {
                Text("Mac display · 2560 × 1600 px")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Button("Reset") {
                label = "Get started"
                color = "#C6F36B"
                radius = 12
                fontSize = 14
                device = "Desktop"
            }
            .buttonStyle(.bordered)
        }
    }

    private var previewPanel: some View {
        SurfaceCard {
            Text("Preview").font(.title3.weight(.bold))
            Group {
                if device == "Mac" {
                    previewCanvas.aspectRatio(2560.0 / 1600.0, contentMode: .fit)
                } else {
                    previewCanvas.frame(height: 220)
                }
            }
            .frame(maxWidth: previewWidth)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            Picker("Code", selection: $codeLanguage) {
                ForEach(languages, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            Text(code)
                .font(.caption.monospaced())
                .textSelection(.enabled)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: "#111827"), in: RoundedRectangle(cornerRadius: 12))
                .foregroundStyle(Color(hex: "#D4E6B5"))
            CopyButton(value: code)
        }
    }

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Customize", title: "Live playground", subtitle: "Adjust a button and copy the generated implementation.")
            HStack(alignment: .top, spacing: 18) {
                controlsPanel
                previewPanel
            }
        }
    }
}

struct EffectsPage: View {
    @State private var theme = "Aurora"
    private let themes = ["Aurora", "Mesh", "Sunset", "Off"]

    private var background: LinearGradient {
        switch theme {
        case "Mesh":
            LinearGradient(colors: [Color(hex: "#C6F36B"), Color(hex: "#A7D9F5"), Color(hex: "#DCCBFA")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "Sunset":
            LinearGradient(colors: [Color(hex: "#FF8B76"), Color(hex: "#DCCBFA"), Color(hex: "#F3B74F")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "Off":
            LinearGradient(colors: [Color(hex: "#F5F6F2"), Color(hex: "#F5F6F2")], startPoint: .top, endPoint: .bottom)
        default:
            LinearGradient(colors: [Color(hex: "#C6F36B"), Color(hex: "#A7D9F5"), Color(hex: "#DCCBFA")], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Depth & motion", title: "3D effects", subtitle: "Explore depth, glass, and ambient background treatments.")
            Picker("Background theme", selection: $theme) {
                ForEach(themes, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            RoundedRectangle(cornerRadius: 20)
                .fill(background)
                .frame(height: 220)
                .overlay {
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles").font(.largeTitle)
                        Text("A little depth goes a long way").font(.title3.bold())
                        Text("Ambient background · \(theme)").font(.caption)
                    }
                    .padding(24)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 14)], spacing: 14) {
                SurfaceCard {
                    Text("Liquid glass").font(.headline)
                    Text("Translucent layers with a soft highlight.")
                        .foregroundStyle(.secondary)
                    CopyButton(value: "background: rgba(255,255,255,.45);\nbackdrop-filter: blur(18px);\nborder: 1px solid rgba(255,255,255,.7);")
                }
                SurfaceCard {
                    Text("Neumorphism").font(.headline)
                    RoundedRectangle(cornerRadius: 16).fill(Color(hex: "#EEF0EB"))
                        .frame(height: 90)
                        .shadow(color: .white, radius: 8, x: -6, y: -6)
                        .shadow(color: .black.opacity(0.12), radius: 8, x: 6, y: 6)
                    CopyButton(value: "background: #eef0eb;\nbox-shadow: 8px 8px 18px #d8dad5, -8px -8px 18px #fff;")
                }
                SurfaceCard {
                    Text("Material").font(.headline)
                    Text("System material adapts to its surroundings.")
                        .padding(18)
                        .frame(maxWidth: .infinity)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
                    CopyButton(value: "SwiftUI: .background(.regularMaterial)")
                }
            }
        }
    }
}

struct GradientsPage: View {
    @State private var selected = "Ocean"
    @State private var start = "#00D1FF"
    @State private var end = "#756BFF"
    private let presets: [(String, String, String)] = [
        ("Ocean", "#00D1FF", "#756BFF"),
        ("Meadow", "#C6F36B", "#41A878"),
        ("Sunset", "#FF8B76", "#F3B74F")
    ]

    private var css: String { "linear-gradient(135deg, \(start), \(end))" }

    var body: some View {
        PageScroll {
            PageHeader(eyebrow: "Color effects", title: "Mesh gradients", subtitle: "Choose a preset and fine-tune its two anchor colors.")
            Picker("Preset", selection: $selected) {
                ForEach(Array(presets.enumerated()), id: \.offset) { entry in
                    Text(entry.element.0).tag(entry.element.0)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: selected) { _, value in
                if let preset = presets.first(where: { $0.0 == value }) {
                    start = preset.1
                    end = preset.2
                }
            }
            SurfaceCard {
                RoundedRectangle(cornerRadius: 18)
                    .fill(LinearGradient(colors: [Color(hex: start), Color(hex: end)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 220)
                HStack {
                    colorField("Start", value: $start)
                    colorField("End", value: $end)
                }
                Text(css).font(.caption.monospaced()).textSelection(.enabled)
                CopyButton(value: css)
            }
        }
    }

    private func colorField(_ title: String, value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption.weight(.semibold))
            TextField("#FFFFFF", text: value).textFieldStyle(.roundedBorder)
        }
    }
}
