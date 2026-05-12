import AppIntents

struct OpenMapIntent: AppIntent {
    static let title: LocalizedStringResource = "Abrir mapa"
    static let description = IntentDescription("Abre el mapa de zonas de riesgo vial de Buenos Aires")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        return .result()
    }
}
