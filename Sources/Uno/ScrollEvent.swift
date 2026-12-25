import CoreGraphics

extension CGEvent {
    /// Notched mouse wheels send discrete events. Trackpads, including their
    /// momentum phase, send continuous ones.
    var isMouseWheel: Bool {
        type == .scrollWheel && getIntegerValueField(.scrollWheelEventIsContinuous) == 0
    }

    /// Reverses the scroll direction on both axes.
    func reverseScroll() {
        reverseAxis(
            line: .scrollWheelEventDeltaAxis1,
            fixed: .scrollWheelEventFixedPtDeltaAxis1,
            point: .scrollWheelEventPointDeltaAxis1
        )
        reverseAxis(
            line: .scrollWheelEventDeltaAxis2,
            fixed: .scrollWheelEventFixedPtDeltaAxis2,
            point: .scrollWheelEventPointDeltaAxis2
        )
    }

    private func reverseAxis(line: CGEventField, fixed: CGEventField, point: CGEventField) {
        // Setting the line delta makes the system recompute the other two, so
        // read everything first and write the line delta before the others.
        let lineDelta = getIntegerValueField(line)
        let fixedDelta = getDoubleValueField(fixed)
        let pointDelta = getIntegerValueField(point)

        setIntegerValueField(line, value: -lineDelta)
        setDoubleValueField(fixed, value: -fixedDelta)
        setIntegerValueField(point, value: -pointDelta)
    }
}
