struct SystemTrackingTime: TrackingTime {
    var instant: ContinuousClock.Instant { ContinuousClock.now }
}
