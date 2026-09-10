import Foundation
import IOSurface
import FBControlCore
import FBSimulatorControl
import SimHelperCore

/// Observes layout only; the existing FBVideoStream still owns frame delivery.
/// All access, including attach/detach, is confined to the video queue.
final class FramebufferMetadata: NSObject, FBFramebufferConsumer {
	private let framebuffer: FBFramebuffer
	private(set) var layout: FramebufferLayout?
	private var stopped = false

	init(simulator: FBSimulator, queue: DispatchQueue) throws {
		let logger = FBControlCoreLoggerFactory.systemLoggerWriting(toStderr: false, withDebugLogging: false)
		framebuffer = try FBFramebuffer.mainScreenSurface(for: simulator, logger: logger)
		super.init()
		if let surface = framebuffer.attach(self, on: queue) {
			didChange(surface)
		}
	}

	func didChange(_ surface: IOSurface?) {
		guard !stopped else { return }
		layout = surface.map {
			FramebufferLayout(width: $0.width, height: $0.height,
				bytesPerRow: $0.bytesPerRow, allocationSize: $0.allocationSize)
		}
	}

	func didReceiveDamage(_ rect: CGRect) {}

	func stop() {
		stopped = true
		framebuffer.detach(self)
		layout = nil
	}
}
