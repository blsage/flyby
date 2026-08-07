import SwiftUI

enum FlybyPalette {
    static let accent = Color.pink
    static let banner = Color.pink
    static let accentDeep = Color.pink.mix(with: .black, by: 0.22)
    static let accentShadow = Color.pink.mix(with: .black, by: 0.45)
    static let plane = Color.pink
    static let planeShade = Color.pink.mix(with: .black, by: 0.18, in: .device)
    static let planeLight = Color.pink.mix(with: .white, by: 0.55, in: .device)
    static let ink = Color(red: 0.09, green: 0.06, blue: 0.09)
}

struct BannerView: View {
    let message: String

    var body: some View {
        Text(message)
            .font(Font(BannerMetrics.font))
            .foregroundStyle(.white)
            .lineLimit(1)
            .padding(.horizontal, BannerMetrics.horizontalPadding)
            .frame(width: BannerMetrics.bannerWidth(for: message), height: BannerMetrics.bannerHeight)
            .background(FlybyPalette.banner)
            .shadow(color: .black.opacity(0.35), radius: 20, x: 0, y: 12)
    }
}
