import Cocoa
import CoreVideo

public final class TimerAnimation {
    public typealias Animations = (_ progress: Double, _ time: TimeInterval) -> Void
    public typealias Completion = (_ finished: Bool) -> Void

    public init(duration: TimeInterval, animations: @escaping Animations, completion: Completion? = nil) {
        self.duration = duration
        self.animations = animations
        self.completion = completion

        firstFrameTimestamp = CACurrentMediaTime()

        var displayLink: CVDisplayLink?
        CVDisplayLinkCreateWithActiveCGDisplays(&displayLink)
        if let displayLink = displayLink {
            CVDisplayLinkSetOutputCallback(displayLink, displayLinkCallback, Unmanaged.passUnretained(self).toOpaque())
            CVDisplayLinkStart(displayLink)
            self.displayLink = displayLink
        }
    }

    deinit {
        invalidate()
    }

    public func invalidate() {
        guard running else { return }
        running = false
        completion?(false)
        if let displayLink = displayLink {
            CVDisplayLinkStop(displayLink)
        }
    }

    private let duration: TimeInterval
    private let animations: Animations
    private let completion: Completion?
    private var displayLink: CVDisplayLink?

    private var running: Bool = true

    private let firstFrameTimestamp: CFTimeInterval

    public func handleFrame() {
        guard running else { return }
        let elapsed = CACurrentMediaTime() - firstFrameTimestamp
        if elapsed >= duration {
            DispatchQueue.main.async {
                self.animations(1, self.duration)
                self.running = false
                self.completion?(true)
                if let displayLink = self.displayLink {
                    CVDisplayLinkStop(displayLink)
                }
            }
        } else {
            DispatchQueue.main.async {
                self.animations(elapsed / self.duration, elapsed)
            }
        }
    }
}

func displayLinkCallback(_ displayLink: CVDisplayLink, _ inNow: UnsafePointer<CVTimeStamp>, _ inOutputTime: UnsafePointer<CVTimeStamp>, _ flagsIn: CVOptionFlags, _ flagsOut: UnsafeMutablePointer<CVOptionFlags>, _ displayLinkContext: UnsafeMutableRawPointer?) -> CVReturn {
    let timerAnimation = Unmanaged<TimerAnimation>.fromOpaque(displayLinkContext!).takeUnretainedValue()
    timerAnimation.handleFrame()
    return kCVReturnSuccess
}
