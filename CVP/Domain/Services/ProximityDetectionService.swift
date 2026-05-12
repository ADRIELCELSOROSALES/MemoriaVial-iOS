import Foundation

actor ProximityDetectionService {
    private let detectUseCase: DetectNearbyZonesUseCase
    private let shouldNotifyUseCase: ShouldNotifyUseCase
    private(set) var eventStream: AsyncStream<ProximityEvent>
    private var continuation: AsyncStream<ProximityEvent>.Continuation?

    init(detectUseCase: DetectNearbyZonesUseCase, shouldNotifyUseCase: ShouldNotifyUseCase) {
        self.detectUseCase = detectUseCase
        self.shouldNotifyUseCase = shouldNotifyUseCase
        let (stream, cont) = AsyncStream<ProximityEvent>.makeStream()
        self.eventStream = stream
        self.continuation = cont
    }

    func process(location: UserLocation, radiusMeters: Double = 150) async {
        let nearby = detectUseCase(location: location, radiusMeters: radiusMeters)
        for zone in nearby {
            guard await shouldNotifyUseCase.shouldNotify(zoneId: zone.id) else { continue }
            await shouldNotifyUseCase.markNotified(zoneId: zone.id)
            continuation?.yield(.entered(zone))
        }
    }
}
