import Testing
@testable import CVP

@Suite("ShouldNotifyUseCase")
struct ShouldNotifyUseCaseTests {

    @Test("First notification for a zone is allowed")
    func firstNotificationAllowed() async {
        let useCase = ShouldNotifyUseCase()
        let result = await useCase.shouldNotify(zoneId: "zone-1")
        #expect(result == true)
    }

    @Test("Second notification for same zone is suppressed")
    func secondNotificationSuppressed() async {
        let useCase = ShouldNotifyUseCase()
        await useCase.markNotified(zoneId: "zone-1")
        let result = await useCase.shouldNotify(zoneId: "zone-1")
        #expect(result == false)
    }

    @Test("Different zones are independent")
    func differentZonesAreIndependent() async {
        let useCase = ShouldNotifyUseCase()
        await useCase.markNotified(zoneId: "zone-A")
        let canNotifyA = await useCase.shouldNotify(zoneId: "zone-A")
        let canNotifyB = await useCase.shouldNotify(zoneId: "zone-B")
        #expect(canNotifyA == false)
        #expect(canNotifyB == true)
    }

    @Test("clearSession allows re-notification")
    func clearSessionResetsState() async {
        let useCase = ShouldNotifyUseCase()
        await useCase.markNotified(zoneId: "zone-1")
        await useCase.clearSession()
        let result = await useCase.shouldNotify(zoneId: "zone-1")
        #expect(result == true)
    }

    @Test("clearSession does not affect zones not yet seen")
    func clearSessionOnEmpty() async {
        let useCase = ShouldNotifyUseCase()
        await useCase.clearSession()
        let result = await useCase.shouldNotify(zoneId: "never-seen")
        #expect(result == true)
    }

    @Test("Multiple marks for same zone do not corrupt state")
    func idempotentMark() async {
        let useCase = ShouldNotifyUseCase()
        await useCase.markNotified(zoneId: "zone-X")
        await useCase.markNotified(zoneId: "zone-X")
        let result = await useCase.shouldNotify(zoneId: "zone-X")
        #expect(result == false)
    }
}
