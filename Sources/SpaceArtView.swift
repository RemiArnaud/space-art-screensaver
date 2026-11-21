import ScreenSaver
import Cocoa
import QuartzCore

/// A macOS screen saver that slowly pans and crossfades through
/// classic painterly space art (John Berkey, Chris Foss).
///
/// Each image is shown for ~24 seconds with a slow Ken Burns zoom,
/// then crossfades into the next. Runs full-screen and in the
/// System Settings preview pane.
final class SpaceArtView: ScreenSaverView {

    /// How long each image stays on screen.
    private static let slideDuration: TimeInterval = 24
    /// Length of the crossfade between images.
    private static let fadeDuration: TimeInterval = 2.5

    /// Image files in Resources/ (without extension), in show order.
    /// To add your own art, drop a .jpg into Resources/ and add its
    /// name here, then rebuild.
    private static let imageNames = [
        "berkey-city-ship",
        "berkey-flyover",
        "berkey-station",
        "berkey-desert",
        "berkey-tether",
        "foss-ship",
    ]

    private var images: [CGImage] = []
    private var layers: [CALayer] = []
    /// Index into `layers` of the currently visible layer.
    private var visibleLayer = 0
    /// Index into `images` of the currently shown image.
    private var currentImage = 0
    private var timer: Timer?

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor
        loadImages()
        buildLayers()
        if let first = images.first, !layers.isEmpty {
            layers[0].contents = first
            layers[0].opacity = 1
            startKenBurns(on: layers[0], zoomIn: true)
        }
    }

    private func loadImages() {
        let bundle = Bundle(for: SpaceArtView.self)
        for name in Self.imageNames {
            guard let url = bundle.url(forResource: name, withExtension: "jpg"),
                  let image = NSImage(contentsOf: url),
                  let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
            else { continue }
            images.append(cg)
        }
    }

    private func buildLayers() {
        guard let root = layer else { return }
        for _ in 0..<2 {
            let sublayer = CALayer()
            sublayer.frame = bounds
            // Fill the screen, cropping edges rather than letterboxing.
            sublayer.contentsGravity = .resizeAspectFill
            sublayer.opacity = 0
            sublayer.masksToBounds = true
            root.addSublayer(sublayer)
            layers.append(sublayer)
        }
    }

    override func resize(withOldSuperviewSize oldSize: NSSize) {
        super.resize(withOldSuperviewSize: oldSize)
        for sublayer in layers {
            sublayer.frame = bounds
        }
    }

    override func startAnimation() {
        super.startAnimation()
        timer?.invalidate()
        timer = Timer.scheduledTimer(
            withTimeInterval: Self.slideDuration, repeats: true
        ) { [weak self] _ in
            self?.advance()
        }
    }

    override func stopAnimation() {
        super.stopAnimation()
        timer?.invalidate()
        timer = nil
    }

    private func advance() {
        guard images.count > 1, layers.count == 2 else { return }
        currentImage = (currentImage + 1) % images.count
        let incoming = layers[1 - visibleLayer]
        let outgoing = layers[visibleLayer]
        incoming.contents = images[currentImage]
        incoming.opacity = 0
        startKenBurns(on: incoming, zoomIn: currentImage % 2 == 0)
        CATransaction.begin()
        CATransaction.setAnimationDuration(Self.fadeDuration)
        incoming.opacity = 1
        outgoing.opacity = 0
        CATransaction.commit()
        visibleLayer = 1 - visibleLayer
    }

    /// Slow zoom in (or out) across the slide's lifetime.
    private func startKenBurns(on sublayer: CALayer, zoomIn: Bool) {
        sublayer.removeAnimation(forKey: "kenburns")
        let zoom = CABasicAnimation(keyPath: "transform.scale")
        zoom.fromValue = zoomIn ? 1.0 : 1.14
        zoom.toValue = zoomIn ? 1.14 : 1.0
        zoom.duration = Self.slideDuration + Self.fadeDuration
        zoom.fillMode = .forwards
        zoom.isRemovedOnCompletion = false
        sublayer.add(zoom, forKey: "kenburns")
    }

    override var hasConfigureSheet: Bool { false }
    override var configureSheet: NSWindow? { nil }
}
