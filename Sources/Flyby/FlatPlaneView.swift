import SwiftUI

struct FlatPlaneView: View {
    private static let planeImage: NSImage? = {
        guard let url = Bundle.main.url(forResource: "plane-emoji", withExtension: "png") else { return nil }
        return NSImage(contentsOf: url)
    }()

    var body: some View {
        if let image = Self.planeImage {
            Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .rotationEffect(.degrees(26))
                .frame(width: BannerMetrics.planeWidth, height: BannerMetrics.planeHeight)
        }
    }
}
