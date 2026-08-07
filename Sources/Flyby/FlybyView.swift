import SwiftUI

struct FlybyView: View {
    let configuration: FlybyConfiguration
    let startDate: Date

    var body: some View {
        GeometryReader { geometry in
            TimelineView(.animation) { context in
                let elapsed = context.date.timeIntervalSince(startDate)
                let progress = configuration.flightProgress(elapsed: elapsed)
                let totalWidth = BannerMetrics.totalWidth(for: configuration.message)
                let travel = geometry.size.width + totalWidth + 160
                let x = -totalWidth - 80 + travel * progress
                let baseY = geometry.size.height * 0.24 + 100

                HStack(spacing: 0) {
                    BannerView(message: configuration.message)

                    RopeShape(bannerY: 0, planeY: 0, sag: 0)
                        .stroke(FlybyPalette.ink.opacity(0.8), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .shadow(color: .white.opacity(0.8), radius: 2)
                        .frame(width: BannerMetrics.ropeWidth, height: BannerMetrics.bannerHeight)

                    PlaneView()
                }
                .frame(height: BannerMetrics.bannerHeight)
                .offset(x: x, y: baseY)
            }
        }
        .ignoresSafeArea()
    }
}
