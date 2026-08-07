import AppKit
import SceneKit

enum PlaneScene {
    @MainActor static func make() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = nil
        scene.lightingEnvironment.contents = environmentImage()
        scene.lightingEnvironment.intensity = 1.5

        let usingModel = useToyBiplane ? modelPlane() : nil
        let plane = usingModel ?? jetPlane()
        plane.eulerAngles = usingModel == nil
            ? SCNVector3(0.22, 0.12, 0.0)
            : SCNVector3(0.05, 1.17, 0.03)
        plane.position = SCNVector3(0, -0.05, 0)
        scene.rootNode.addChildNode(plane)

        let camera = SCNNode()
        camera.camera = SCNCamera()
        camera.camera?.fieldOfView = 32
        camera.camera?.projectionDirection = .horizontal
        camera.camera?.zNear = 0.1
        camera.position = SCNVector3(0, 3.0, 5.9)
        let lookAt = SCNLookAtConstraint(target: plane)
        lookAt.isGimbalLockEnabled = true
        camera.constraints = [lookAt]
        scene.rootNode.addChildNode(camera)

        scene.rootNode.addChildNode(keyLight())
        scene.rootNode.addChildNode(rimLight())

        return scene
    }

    @MainActor static var useToyBiplane = false
    @MainActor static var useJet = false

    private static func jetPlane() -> SCNNode {
        let jet = SCNNode()

        let body = SCNCapsule(capRadius: 0.22, height: 4.6)
        body.radialSegmentCount = 48
        body.materials = [material(bodyColor, roughness: 0.28)]
        let fuselage = SCNNode(geometry: body)
        fuselage.eulerAngles.z = -.pi / 2
        fuselage.position = SCNVector3(0.1, 0, 0)
        jet.addChildNode(fuselage)

        let nose = SCNCone(topRadius: 0.1, bottomRadius: 0.22, height: 0.45)
        nose.radialSegmentCount = 40
        nose.materials = [material(bodyColor, roughness: 0.28)]
        let noseNode = SCNNode(geometry: nose)
        noseNode.eulerAngles.z = -.pi / 2
        noseNode.position = SCNVector3(2.46, 0, 0)
        jet.addChildNode(noseNode)

        let tailCone = SCNCone(topRadius: 0.03, bottomRadius: 0.22, height: 1.35)
        tailCone.radialSegmentCount = 40
        tailCone.materials = [material(bodyColor, roughness: 0.28)]
        let tailNode = SCNNode(geometry: tailCone)
        tailNode.eulerAngles.z = .pi / 2
        tailNode.position = SCNVector3(-2.72, 0.16, 0)
        tailNode.eulerAngles.y = 0
        jet.addChildNode(tailNode)

        let windows = SCNBox(width: 3.0, height: 0.1, length: 0.1, chamferRadius: 0.05)
        windows.materials = [material(darkColor, roughness: 0.1, metalness: 0.6)]
        for side in [1.0, -1.0] {
            let node = SCNNode(geometry: windows.copy() as? SCNGeometry)
            node.position = SCNVector3(0.5, 0.1, 0.24 * side)
            jet.addChildNode(node)
        }

        let cockpit = SCNSphere(radius: 0.2)
        cockpit.segmentCount = 32
        cockpit.materials = [material(darkColor, roughness: 0.05, metalness: 0.7)]
        let cockpitNode = SCNNode(geometry: cockpit)
        cockpitNode.scale = SCNVector3(1.5, 0.7, 0.95)
        cockpitNode.position = SCNVector3(2.15, 0.14, 0)
        jet.addChildNode(cockpitNode)

        for mirrored in [false, true] {
            jet.addChildNode(sweptWing(mirrored: mirrored))
            jet.addChildNode(engine(mirrored: mirrored))
            jet.addChildNode(sweptStabilizer(mirrored: mirrored))
        }
        jet.addChildNode(verticalTail())

        return jet
    }

    private static func sweptWing(mirrored: Bool) -> SCNNode {
        let planform: [CGPoint] = [
            CGPoint(x: 0.62, y: 0),
            CGPoint(x: -0.42, y: 2.45),
            CGPoint(x: -0.58, y: 2.82),
            CGPoint(x: -0.74, y: 2.82),
            CGPoint(x: -0.76, y: 2.35),
            CGPoint(x: -0.72, y: 0),
        ]
        let node = SCNNode(geometry: extruded(planform, depth: 0.09, material: material(bodyColor, roughness: 0.3)))
        node.eulerAngles = SCNVector3(.pi / 2, 0, mirrored ? -0.06 : 0.06)
        node.position = SCNVector3(-0.15, -0.19, 0)
        node.scale = SCNVector3(1, mirrored ? -1 : 1, 1)
        return node
    }

    private static func engine(mirrored: Bool) -> SCNNode {
        let holder = SCNNode()
        let z = mirrored ? -1.15 : 1.15

        let nacelle = SCNCylinder(radius: 0.16, height: 0.8)
        nacelle.radialSegmentCount = 32
        nacelle.materials = [material(bodyColor, roughness: 0.25)]
        let nacelleNode = SCNNode(geometry: nacelle)
        nacelleNode.eulerAngles.z = .pi / 2
        nacelleNode.position = SCNVector3(0.22, -0.36, z)
        holder.addChildNode(nacelleNode)

        let intake = SCNTorus(ringRadius: 0.15, pipeRadius: 0.03)
        intake.ringSegmentCount = 32
        intake.materials = [material(darkColor, roughness: 0.2, metalness: 0.7)]
        let intakeNode = SCNNode(geometry: intake)
        intakeNode.eulerAngles.z = .pi / 2
        intakeNode.position = SCNVector3(0.62, -0.36, z)
        holder.addChildNode(intakeNode)

        let pylon = SCNBox(width: 0.5, height: 0.3, length: 0.08, chamferRadius: 0.03)
        pylon.materials = [material(bodyColor, roughness: 0.3)]
        let pylonNode = SCNNode(geometry: pylon)
        pylonNode.position = SCNVector3(0.15, -0.24, z)
        holder.addChildNode(pylonNode)

        return holder
    }

    private static func verticalTail() -> SCNNode {
        let planform: [CGPoint] = [
            CGPoint(x: 0.45, y: 0),
            CGPoint(x: -0.62, y: 1.42),
            CGPoint(x: -1.02, y: 1.42),
            CGPoint(x: -0.9, y: 0),
        ]
        let node = SCNNode(geometry: extruded(planform, depth: 0.07, material: material(bodyColor, roughness: 0.3)))
        node.position = SCNVector3(-2.05, 0.18, 0)
        return node
    }

    private static func sweptStabilizer(mirrored: Bool) -> SCNNode {
        let planform: [CGPoint] = [
            CGPoint(x: 0.42, y: 0),
            CGPoint(x: -0.18, y: 0.92),
            CGPoint(x: -0.42, y: 0.92),
            CGPoint(x: -0.5, y: 0),
        ]
        let node = SCNNode(geometry: extruded(planform, depth: 0.07, material: material(bodyColor, roughness: 0.3)))
        node.eulerAngles = SCNVector3(.pi / 2, 0, mirrored ? -0.05 : 0.05)
        node.position = SCNVector3(-2.5, 0.18, 0)
        node.scale = SCNVector3(1, mirrored ? -1 : 1, 1)
        return node
    }

    private static func modelPlane() -> SCNNode? {
        guard let url = Bundle.main.url(forResource: "toy_biplane", withExtension: "usdz") else { return nil }

        let source = SCNSceneSource(url: url, options: [
            .animationImportPolicy: SCNSceneSource.AnimationImportPolicy.playRepeatedly
        ])
        guard let modelScene = source?.scene(options: nil) else { return nil }

        let model = SCNNode()
        for child in modelScene.rootNode.childNodes {
            model.addChildNode(child)
        }

        var minimum = SCNVector3Zero
        var maximum = SCNVector3Zero
        model.__getBoundingBoxMin(&minimum, max: &maximum)

        let span = SCNVector3(maximum.x - minimum.x, maximum.y - minimum.y, maximum.z - minimum.z)
        let longest = max(span.x, max(span.y, span.z))
        guard longest > 0 else { return nil }

        let scale = 4.2 / longest
        model.scale = SCNVector3(scale, scale, scale)
        model.position = SCNVector3(
            -(minimum.x + span.x / 2) * scale,
            -(minimum.y + span.y / 2) * scale,
            -(minimum.z + span.z / 2) * scale
        )

        tintPink(model)

        let container = SCNNode()
        container.addChildNode(model)
        return container
    }

    private static func tintPink(_ node: SCNNode) {
        node.enumerateHierarchy { child, _ in
            for material in child.geometry?.materials ?? [] {
                material.lightingModel = .physicallyBased
                material.diffuse.contents = bodyColor
                material.multiply.contents = nil
                material.ambientOcclusion.contents = nil
                material.emission.contents = nil
                material.metalness.contents = 0.05
                material.roughness.contents = 0.42
            }
        }
    }

    private static func proceduralPlane() -> SCNNode {
        let plane = SCNNode()
        plane.addChildNode(fuselage())
        plane.addChildNode(tailBoom())
        plane.addChildNode(canopy())
        plane.addChildNode(wing(mirrored: false))
        plane.addChildNode(wing(mirrored: true))
        plane.addChildNode(tailFin())
        plane.addChildNode(stabilizer(mirrored: false))
        plane.addChildNode(stabilizer(mirrored: true))
        plane.addChildNode(spinner())
        plane.addChildNode(propeller())
        plane.addChildNode(gear(z: 0.4))
        plane.addChildNode(gear(z: -0.4))
        return plane
    }

    private static var bodyColor: NSColor { .systemPink }
    private static var trimColor: NSColor { NSColor(srgbRed: 0.97, green: 0.97, blue: 0.98, alpha: 1) }
    private static var bladeColor: NSColor { NSColor(srgbRed: 0.62, green: 0.63, blue: 0.68, alpha: 1) }
    private static var darkColor: NSColor { NSColor(srgbRed: 0.13, green: 0.12, blue: 0.15, alpha: 1) }

    private static func material(_ color: NSColor, roughness: Double = 0.35, metalness: Double = 0.08) -> SCNMaterial {
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = color
        material.roughness.contents = roughness
        material.metalness.contents = metalness
        material.isDoubleSided = true
        return material
    }

    private static func environmentImage() -> NSImage {
        let size = NSSize(width: 256, height: 128)
        let image = NSImage(size: size)
        image.lockFocus()
        let gradient = NSGradient(colors: [
            NSColor(srgbRed: 1.0, green: 1.0, blue: 1.0, alpha: 1),
            NSColor(srgbRed: 0.72, green: 0.80, blue: 0.92, alpha: 1),
            NSColor(srgbRed: 0.30, green: 0.30, blue: 0.34, alpha: 1),
            NSColor(srgbRed: 0.10, green: 0.10, blue: 0.12, alpha: 1),
        ], atLocations: [0.0, 0.45, 0.62, 1.0], colorSpace: .sRGB)
        gradient?.draw(in: NSRect(origin: .zero, size: size), angle: -90)
        image.unlockFocus()
        return image
    }

    private static func extruded(_ points: [CGPoint], depth: Double, material fill: SCNMaterial) -> SCNGeometry {
        let path = NSBezierPath()
        path.move(to: points[0])
        for point in points.dropFirst() {
            path.line(to: point)
        }
        path.close()
        path.flatness = 0.01

        let shape = SCNShape(path: path, extrusionDepth: depth)
        shape.chamferRadius = min(depth * 0.4, 0.02)
        shape.materials = [fill]
        return shape
    }

    private static func fuselage() -> SCNNode {
        let body = SCNCapsule(capRadius: 0.31, height: 2.5)
        body.radialSegmentCount = 48
        body.heightSegmentCount = 12
        body.materials = [material(bodyColor)]
        let node = SCNNode(geometry: body)
        node.eulerAngles.z = -.pi / 2
        node.scale = SCNVector3(1, 1, 0.92)
        node.position = SCNVector3(0.52, 0, 0)
        return node
    }

    private static func tailBoom() -> SCNNode {
        let boom = SCNCone(topRadius: 0.08, bottomRadius: 0.31, height: 1.85)
        boom.radialSegmentCount = 40
        boom.materials = [material(bodyColor)]
        let node = SCNNode(geometry: boom)
        node.eulerAngles.z = .pi / 2
        node.scale = SCNVector3(1, 1, 0.92)
        node.position = SCNVector3(-0.85, 0.03, 0)
        return node
    }

    private static func canopy() -> SCNNode {
        let bubble = SCNSphere(radius: 0.3)
        bubble.segmentCount = 40
        bubble.materials = [material(NSColor(srgbRed: 0.13, green: 0.17, blue: 0.26, alpha: 1), roughness: 0.05, metalness: 0.35)]
        let node = SCNNode(geometry: bubble)
        node.scale = SCNVector3(1.55, 0.62, 0.78)
        node.position = SCNVector3(0.42, 0.22, 0)
        return node
    }

    private static func wing(mirrored: Bool) -> SCNNode {
        let planform: [CGPoint] = [
            CGPoint(x: 0.46, y: 0),
            CGPoint(x: 0.34, y: 1.42),
            CGPoint(x: 0.22, y: 1.66),
            CGPoint(x: 0.02, y: 1.72),
            CGPoint(x: -0.2, y: 1.6),
            CGPoint(x: -0.42, y: 0),
        ]
        let node = SCNNode(geometry: extruded(planform, depth: 0.075, material: material(bodyColor, roughness: 0.3)))
        node.eulerAngles = SCNVector3(.pi / 2, 0, mirrored ? -0.1 : 0.1)
        node.position = SCNVector3(0.34, 0.36, 0)
        node.scale = SCNVector3(1, mirrored ? -1 : 1, 1)
        return node
    }

    private static func tailFin() -> SCNNode {
        let planform: [CGPoint] = [
            CGPoint(x: 0.34, y: 0),
            CGPoint(x: 0.1, y: 0.56),
            CGPoint(x: -0.06, y: 0.64),
            CGPoint(x: -0.24, y: 0.58),
            CGPoint(x: -0.34, y: 0),
        ]
        let node = SCNNode(geometry: extruded(planform, depth: 0.06, material: material(bodyColor, roughness: 0.3)))
        node.position = SCNVector3(-1.66, 0.16, 0)
        return node
    }

    private static func stabilizer(mirrored: Bool) -> SCNNode {
        let planform: [CGPoint] = [
            CGPoint(x: 0.26, y: 0),
            CGPoint(x: 0.14, y: 0.62),
            CGPoint(x: -0.04, y: 0.7),
            CGPoint(x: -0.24, y: 0.6),
            CGPoint(x: -0.3, y: 0),
        ]
        let node = SCNNode(geometry: extruded(planform, depth: 0.055, material: material(bodyColor, roughness: 0.3)))
        node.eulerAngles.x = .pi / 2
        node.position = SCNVector3(-1.62, 0.06, 0)
        node.scale = SCNVector3(1, mirrored ? -1 : 1, 1)
        return node
    }

    private static func spinner() -> SCNNode {
        let cone = SCNCone(topRadius: 0.03, bottomRadius: 0.28, height: 0.4)
        cone.radialSegmentCount = 36
        cone.materials = [material(trimColor, roughness: 0.18, metalness: 0.5)]
        let node = SCNNode(geometry: cone)
        node.eulerAngles.z = -.pi / 2
        node.position = SCNVector3(1.95, 0, 0)
        return node
    }

    private static func propeller() -> SCNNode {
        let hub = SCNNode()
        hub.position = SCNVector3(2.08, 0, 0)

        let bladeShape: [CGPoint] = [
            CGPoint(x: 0.07, y: 0.06),
            CGPoint(x: 0.11, y: 0.5),
            CGPoint(x: 0.05, y: 0.82),
            CGPoint(x: -0.06, y: 0.82),
            CGPoint(x: -0.1, y: 0.5),
            CGPoint(x: -0.07, y: 0.06),
        ]

        for angle in [0.0, Double.pi] {
            let blade = SCNNode(geometry: extruded(bladeShape, depth: 0.035, material: material(bladeColor, roughness: 0.3, metalness: 0.35)))
            blade.eulerAngles = SCNVector3(0, .pi / 2, angle)
            hub.addChildNode(blade)
        }

        hub.addChildNode(propellerDisc())
        hub.runAction(.repeatForever(.rotateBy(x: .pi * 2, y: 0, z: 0, duration: 0.26)))
        return hub
    }

    private static func propellerDisc() -> SCNNode {
        let disc = SCNCylinder(radius: 0.8, height: 0.012)
        disc.radialSegmentCount = 48

        let sheen = SCNMaterial()
        sheen.lightingModel = .constant
        sheen.diffuse.contents = NSColor(white: 0.92, alpha: 1)
        sheen.transparency = 0.17
        sheen.isDoubleSided = true
        sheen.writesToDepthBuffer = false
        sheen.blendMode = .alpha
        disc.materials = [sheen]

        let node = SCNNode(geometry: disc)
        node.eulerAngles.z = .pi / 2
        node.renderingOrder = 10
        return node
    }

    private static func gear(z: Double) -> SCNNode {
        let holder = SCNNode()

        let leg = SCNCylinder(radius: 0.026, height: 0.32)
        leg.materials = [material(darkColor, roughness: 0.5)]
        let legNode = SCNNode(geometry: leg)
        legNode.position = SCNVector3(0.6, -0.32, z * 0.5)
        legNode.eulerAngles.x = z > 0 ? -0.55 : 0.55
        holder.addChildNode(legNode)

        let tire = SCNTorus(ringRadius: 0.11, pipeRadius: 0.05)
        tire.ringSegmentCount = 32
        tire.materials = [material(darkColor, roughness: 0.6, metalness: 0)]
        let tireNode = SCNNode(geometry: tire)
        tireNode.position = SCNVector3(0.6, -0.48, z * 0.85)
        tireNode.eulerAngles.x = .pi / 2
        holder.addChildNode(tireNode)

        return holder
    }

    private static func keyLight() -> SCNNode {
        let light = SCNLight()
        light.type = .directional
        light.intensity = 900
        light.color = NSColor(white: 1.0, alpha: 1)
        let node = SCNNode()
        node.light = light
        node.eulerAngles = SCNVector3(-0.65, 0.45, 0)
        return node
    }

    private static func rimLight() -> SCNNode {
        let light = SCNLight()
        light.type = .directional
        light.intensity = 600
        light.color = NSColor(srgbRed: 0.8, green: 0.88, blue: 1.0, alpha: 1)
        let node = SCNNode()
        node.light = light
        node.eulerAngles = SCNVector3(0.5, -2.4, 0)
        return node
    }
}
