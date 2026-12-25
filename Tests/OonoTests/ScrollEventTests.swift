import CoreGraphics
import Testing

@testable import Oono

private func scrollEvent(
    _ units: CGScrollEventUnit, vertical: Int32 = 0, horizontal: Int32 = 0
) throws -> CGEvent {
    try #require(
        CGEvent(
            scrollWheelEvent2Source: nil, units: units, wheelCount: 2,
            wheel1: vertical, wheel2: horizontal, wheel3: 0))
}

@Test func lineEventsComeFromAMouseWheel() throws {
    #expect(try scrollEvent(.line, vertical: 1).isMouseWheel)
}

@Test func continuousEventsDoNot() throws {
    #expect(try !scrollEvent(.pixel, vertical: 10).isMouseWheel)
}

@Test func otherEventsAreNotAMouseWheel() throws {
    let event = try #require(CGEvent(source: nil))
    #expect(!event.isMouseWheel)
}

@Test func reversesEveryDeltaOnBothAxes() throws {
    let event = try scrollEvent(.line, vertical: 3, horizontal: -2)

    // Accelerated wheels send values that aren't simple multiples of each other.
    event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: 3.5)
    event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: 37)
    event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2, value: -2.25)
    event.setIntegerValueField(.scrollWheelEventPointDeltaAxis2, value: -21)

    event.reverseScroll()

    #expect(event.getIntegerValueField(.scrollWheelEventDeltaAxis1) == -3)
    #expect(event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1) == -3.5)
    #expect(event.getIntegerValueField(.scrollWheelEventPointDeltaAxis1) == -37)
    #expect(event.getIntegerValueField(.scrollWheelEventDeltaAxis2) == 2)
    #expect(event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2) == 2.25)
    #expect(event.getIntegerValueField(.scrollWheelEventPointDeltaAxis2) == 21)
}
