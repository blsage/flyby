import AppKit

struct FlybyConfiguration {
    var message = "Meeting with Antoine in 5 min"
    var duration = 29.3
    var loops = true
    var gap = 5.0
    var sound = false
    var allScreens = false
    var freeze = false
    var style = PlaneStyle.classic

    func flightProgress(elapsed: Double) -> Double {
        guard !freeze else { return 0.42 }
        guard loops else { return min(max(elapsed / duration, 0), 1) }
        let cycle = elapsed.truncatingRemainder(dividingBy: duration + gap)
        return min(max(cycle / duration, 0), 1)
    }

    static func fromDefaults() -> FlybyConfiguration {
        let defaults = UserDefaults.standard
        var configuration = FlybyConfiguration()
        if let raw = defaults.string(forKey: "style"), let style = PlaneStyle(rawValue: raw) {
            configuration.style = style
        }
        configuration.sound = defaults.bool(forKey: "sound")
        configuration.allScreens = defaults.object(forKey: "allScreens") as? Bool ?? true
        return configuration
    }

    static func parse(_ arguments: [String]) -> FlybyConfiguration {
        var configuration = FlybyConfiguration()
        var positional: [String] = []
        var index = 0

        while index < arguments.count {
            let argument = arguments[index]
            switch argument {
            case "--loop":
                configuration.loops = true
            case "--once":
                configuration.loops = false
            case "--jet":
                configuration.style = .jet
            case "--biplane":
                configuration.style = .biplane
            case "--freeze":
                configuration.freeze = true
            case "--sound":
                configuration.sound = true
            case "--all-screens":
                configuration.allScreens = true
            case "--gap":
                index += 1
                if index < arguments.count, let value = Double(arguments[index]) {
                    configuration.gap = value
                }
            case "--duration":
                index += 1
                if index < arguments.count, let value = Double(arguments[index]) {
                    configuration.duration = value
                }
            default:
                positional.append(argument)
            }
            index += 1
        }

        if !positional.isEmpty {
            configuration.message = positional.joined(separator: " ")
        }
        return configuration
    }
}

enum BannerMetrics {
    static let fontSize = 26.0
    static let bannerHeight = 86.0
    static let horizontalPadding = 37.0
    static let ropeWidth = 53.0
    static let planeWidth = 124.0
    static let planeHeight = 99.0

    @MainActor static let font: NSFont = {
        let base = NSFont.systemFont(ofSize: fontSize, weight: .heavy)
        guard let descriptor = base.fontDescriptor.withDesign(.rounded) else { return base }
        return NSFont(descriptor: descriptor, size: fontSize) ?? base
    }()

    @MainActor static func bannerWidth(for message: String) -> Double {
        let width = (message as NSString).size(withAttributes: [.font: font]).width
        return width + horizontalPadding * 2
    }

    @MainActor static func totalWidth(for message: String) -> Double {
        bannerWidth(for: message) + ropeWidth + planeWidth
    }
}
