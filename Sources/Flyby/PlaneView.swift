import SceneKit
import SwiftUI

struct PlaneView: View {
    var body: some View {
        if PlaneScene.useToyBiplane || PlaneScene.useJet {
            PlaneSceneView()
                .frame(width: BannerMetrics.planeWidth, height: BannerMetrics.planeHeight)
        } else {
            FlatPlaneView()
        }
    }
}

private struct PlaneSceneView: NSViewRepresentable {
    func makeNSView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = PlaneScene.make()
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling4X
        view.allowsCameraControl = false
        view.autoenablesDefaultLighting = false
        view.isPlaying = true
        view.rendersContinuously = true
        view.wantsLayer = true
        view.layer?.isOpaque = false
        view.layer?.backgroundColor = NSColor.clear.cgColor
        return view
    }

    func updateNSView(_ nsView: SCNView, context: Context) {}
}

struct RopeShape: Shape {
    var bannerY: Double
    var planeY: Double
    var sag: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let start = CGPoint(x: rect.minX, y: rect.midY + bannerY)
        let end = CGPoint(x: rect.maxX, y: rect.midY + planeY)
        path.move(to: start)
        path.addQuadCurve(to: end, control: CGPoint(x: rect.midX, y: (start.y + end.y) / 2 + sag))
        return path
    }
}
