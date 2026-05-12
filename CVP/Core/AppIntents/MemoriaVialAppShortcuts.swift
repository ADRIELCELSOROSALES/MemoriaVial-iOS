import AppIntents

struct MemoriaVialAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenMapIntent(),
            phrases: [
                "Abrir \(.applicationName)",
                "Mostrar mapa en \(.applicationName)",
                "Ver zonas de riesgo en \(.applicationName)"
            ],
            shortTitle: "Abrir mapa",
            systemImageName: "map.fill"
        )
    }
}
