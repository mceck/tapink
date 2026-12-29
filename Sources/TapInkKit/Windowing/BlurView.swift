import AppKit

/// Live-blurs whatever is on screen behind it, limited to the area `drawMask` paints. Sits
/// underneath `CanvasView`, so annotations always stay sharp on top of a censored area.
///
/// Uses the private `CABackdropLayer`/`CAFilter` pair (what `NSVisualEffectView` is built on):
/// no public API blurs content behind the window with an adjustable radius and no tint.
final class BlurView: NSView {
    private static let backdropClass = NSClassFromString("CABackdropLayer") as? CALayer.Type

    private let maskLayer: MaskLayer
    private var radius: Double?

    init(frame: NSRect, drawMask: @escaping () -> Void) {
        maskLayer = MaskLayer()
        maskLayer.drawMask = drawMask
        super.init(frame: frame)
        wantsLayer = true
        layer?.mask = maskLayer
        isHidden = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func makeBackingLayer() -> CALayer {
        guard let backdropClass = Self.backdropClass else {
            // This censors content: if the private class ever disappears, cover rather than reveal.
            let cover = CALayer()
            cover.backgroundColor = NSColor.gray.cgColor
            return cover
        }
        let backdrop = backdropClass.init()
        backdrop.setValue(true, forKey: "windowServerAware")
        return backdrop
    }

    func refresh(radius: Double) {
        if radius != self.radius {
            self.radius = radius
            layer?.filters = [Self.gaussianBlur(radius: radius)].compactMap { $0 }
        }
        maskLayer.frame = bounds
        maskLayer.contentsScale = window?.backingScaleFactor ?? 2
        maskLayer.setNeedsDisplay()
    }

    private static func gaussianBlur(radius: Double) -> NSObject? {
        let filterClass = NSClassFromString("CAFilter") as? NSObject.Type
        let filter = filterClass?.perform(NSSelectorFromString("filterWithType:"), with: "gaussianBlur")?
            .takeUnretainedValue() as? NSObject
        filter?.setValue(radius, forKey: "inputRadius")
        filter?.setValue(true, forKey: "inputNormalizeEdges")
        return filter
    }
}

private final class MaskLayer: CALayer {
    var drawMask: (() -> Void)?

    override func draw(in context: CGContext) {
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        drawMask?()
        NSGraphicsContext.restoreGraphicsState()
    }

    /// No implicit animations: the mask must track the brush exactly.
    override func action(forKey event: String) -> CAAction? { nil }
}
