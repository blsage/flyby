enum PlaneStyle: String, CaseIterable {
    case classic
    case biplane
    case jet

    var label: String {
        switch self {
        case .classic: "Classic"
        case .biplane: "Biplane"
        case .jet: "Jet"
        }
    }
}
