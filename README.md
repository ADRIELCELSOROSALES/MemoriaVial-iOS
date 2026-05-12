# Memoria Vial — iOS

App de seguridad vial para Buenos Aires. Muestra sobre un mapa interactivo las zonas con historial de siniestros registrados para que conductores y peatones circulen con mayor conciencia del riesgo.

Datos públicos del **Observatorio de Movilidad y Seguridad Vial — GCBA**.

---

## Características

- **Mapa interactivo** con 5.075 zonas de riesgo vial de Buenos Aires
- **Tres niveles de severidad** por color y tamaño de círculo:
  - 🟡 **Leve** — sin víctimas fatales ni heridos graves
  - 🟠 **Grave** — uno o más heridos graves (sin fatalidades)
  - 🔴 **Fatal** — una o más víctimas mortales
- **Tamaño de círculo data-driven** según cantidad de siniestros (pequeño / mediano / grande)
- **Ficha de zona** al tocar un punto: patrón de accidentes, horario pico, día predominante, modo de víctima, tipo de vía, comuna
- **Alerta de proximidad** cuando el usuario se acerca a menos de 150 m de una zona de riesgo
- **Notificación push** si la app está en segundo plano al entrar en zona de riesgo
- **Onboarding** con solicitud de permisos de ubicación
- **Tema claro/oscuro** (estilo Positron / Dark de OpenFreeMap)
- **Modo sin zonas** (toggle para ocultar los círculos en el mapa)
- **Configuración** persistente: radio de alerta, hápticos, notificaciones

---

## Stack tecnológico

| Capa | Tecnología |
|------|-----------|
| Lenguaje | Swift 6 |
| UI | SwiftUI + `@Observable` (Observation framework) |
| Concurrencia | Swift Concurrency — `async/await`, `actor`, `AsyncStream` |
| Mapa | MapLibre Native iOS (`maplibre-gl-native-distribution`) |
| Localización | CoreLocation |
| Notificaciones | UserNotifications |
| Persistencia | `UserDefaults` vía `@AppStorage` |
| Logging | OSLog + OSSignposter |
| Tests | XCTest |
| Datos | GeoJSON (bundle local) |

---

## Arquitectura

El proyecto sigue una arquitectura en capas inspirada en Clean Architecture, adaptada al modelo de actores de Swift 6.

```
┌──────────────────────────────────────────┐
│              Presentation                │
│  MapView · ZoneDetailSheet · Onboarding  │
│  Settings · MapViewModel (@Observable)   │
└─────────────────┬────────────────────────┘
                  │ usa
┌─────────────────▼────────────────────────┐
│                Domain                    │
│  RiskZone · Severity · UserLocation      │
│  DetectNearbyZonesUseCase                │
│  ShouldNotifyUseCase                     │
│  ProximityDetectionService (actor)       │
│  GeohashIndex · Geohash · DistanceUtils  │
└─────────────────┬────────────────────────┘
                  │ implementado por
┌─────────────────▼────────────────────────┐
│                 Data                     │
│  GeoJsonLoader (actor)                   │
│  RiskZoneMapper · GeoJsonDTO             │
│  RiskZoneRepositoryImpl (actor)          │
│  LocationService (@MainActor)            │
│  NotificationService                     │
│  SettingsStore                           │
└──────────────────────────────────────────┘
```

### Decisiones de diseño relevantes

**Swift 6 + `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`**
Todo el código UI vive implícitamente en `@MainActor`. La capa de dominio (puro cómputo) usa `nonisolated` en métodos y `nonisolated(unsafe)` en constantes estáticas para poder ejecutarse desde cualquier contexto sin saltos de actor.

**Índice espacial con Geohash**
`GeohashIndex` agrupa las zonas en un diccionario `[String: [RiskZone]]` usando Geohash de precisión 7 (~150 m × 150 m). Las consultas de proximidad buscan solo el bucket central + los 8 vecinos, evitando iterar las 5.075 zonas en cada actualización de GPS.

**`ProximityDetectionService` como actor**
Garantiza que el estado de "ya notificado" se actualice sin condiciones de carrera, independientemente del hilo en que lleguen las actualizaciones de ubicación.

**`GeoJsonLoader` como actor**
Serializa la lectura y decodificación del GeoJSON; el repositorio añade una capa de caché en memoria (`var cache: [RiskZone]?`) para que sucesivas llamadas sean O(1).

---

## Estructura del proyecto

```
CVP/
├── MemoriaVialApp.swift          # Entry point, AppContainer injection
│
├── Core/
│   ├── DesignSystem/
│   │   ├── Colors.swift          # Color + ShapeStyle extensions
│   │   ├── Typography.swift      # appText() modifier
│   │   ├── Spacing.swift         # AppSpacing constants
│   │   ├── Animations.swift      # appStandard / appEmphasized
│   │   ├── Shapes.swift          # AppShapes
│   │   └── Components/           # AppButton, AppCard, AppChip, AppStatItem…
│   ├── Extensions/
│   └── AppIntents/               # Siri Shortcuts
│
├── DI/
│   └── AppContainer.swift        # Dependencias compartidas
│
├── Domain/
│   ├── Models/
│   │   ├── RiskZone.swift        # Entidad principal
│   │   ├── Severity.swift        # .low / .medium / .high + color/label
│   │   ├── Coordinate2D.swift
│   │   ├── UserLocation.swift
│   │   └── ProximityEvent.swift
│   ├── Services/
│   │   └── ProximityDetectionService.swift
│   ├── Spatial/
│   │   ├── Geohash.swift         # Encode/decode/neighbors
│   │   ├── GeohashIndex.swift    # Índice espacial O(1)
│   │   └── DistanceUtils.swift   # Haversine + bearing
│   └── UseCases/
│       ├── DetectNearbyZonesUseCase.swift
│       └── ShouldNotifyUseCase.swift
│
├── Data/
│   ├── Local/
│   │   ├── GeoJsonLoader.swift   # actor — lee y decodifica risk_zones.geojson
│   │   ├── RiskZoneMapper.swift  # FeatureDTO → RiskZone (con filtro geográfico)
│   │   └── DTOs/GeoJsonDTO.swift # Structs Decodable con init(from:) nonisolated
│   ├── Location/
│   │   └── LocationService.swift # @MainActor, CLLocationManagerDelegate
│   ├── Notifications/
│   │   └── NotificationService.swift
│   ├── Preferences/
│   │   └── SettingsStore.swift   # @Observable + UserDefaults
│   └── Repositories/
│       ├── RiskZoneRepository.swift
│       └── LocationRepository.swift
│
├── Presentation/
│   ├── Map/
│   │   ├── MapView.swift
│   │   ├── MapViewModel.swift    # @Observable @MainActor
│   │   ├── MapLibreView.swift    # UIViewRepresentable + Coordinator
│   │   ├── ZoneRenderer.swift    # MLNCircleStyleLayer, data-driven radius
│   │   ├── MapStyle.swift        # OpenFreeMap URLs
│   │   └── Components/           # AlertBanner, CenterLocationButton…
│   ├── Onboarding/
│   ├── Settings/
│   ├── Welcome/
│   └── ZoneDetail/
│       └── ZoneDetailSheet.swift # Ficha de zona con patrón de accidentes
│
└── Resources/
    ├── risk_zones.geojson        # 5.075 zonas — 3 MB
    ├── Localizable.xcstrings
    └── PrivacyInfo.xcprivacy

CVPTests/                         # 11 suites de test unitarios
```

---

## Modelo de datos — `RiskZone`

Cada zona se construye a partir de un feature GeoJSON del OMSV:

| Propiedad Swift | Campo JSON | Descripción |
|---|---|---|
| `id` | `id` | Identificador único (`zone_0001`…) |
| `coordinate` | `geometry.coordinates` | Punto central (lon, lat → GeoJSON) |
| `crashCount` | `incident_count` | Cantidad de siniestros distintos |
| `mortalCount` | `mortal_count` | Víctimas fatales |
| `graveCount` | `grave_count` | Heridos graves |
| `lveCount` | `leve_count` | Heridos leves |
| `hourRange` | `predominant_hour_range` | Ej.: `"16-19"` |
| `weekday` | `predominant_weekday` | Ej.: `"martes"` |
| `viaType` | `via_type` | `AVENIDA / CALLE / AUTOPISTA` |
| `victimMode` | `predominant_victim_mode` | `MOTO / AUTO / PEATON`… |
| `commune` | `comuna` | Ej.: `"Comuna 7"` |
| `addressLabel` | `address_label` | Ej.: `"NAZCA AV. y YERBAL"` |

### Severidad (computed, nonisolated)

```swift
var severity: Severity {
    if mortalCount > 0 { return .high }   // 🔴 Fatal  — 415 zonas
    if graveCount  > 0 { return .medium } // 🟠 Grave  — 1009 zonas
    return .low                           // 🟡 Leve   — 3651 zonas
}
```

### Tamaño de círculo en mapa (data-driven)

Thresholds sobre `crashCount` (mediana = 5, p75 = 9, p90 = 16):

| Rango | Radio círculo | Radio glow |
|---|---|---|
| < 8 siniestros  | 12 pt | 18 pt |
| 8 – 15          | 18 pt | 26 pt |
| ≥ 16            | 26 pt | 36 pt |

---

## Lógica de proximidad

```
LocationService ──AsyncStream<UserLocation>──▶ MapViewModel
                                                    │
                                              ProximityDetectionService (actor)
                                                    │
                                         DetectNearbyZonesUseCase
                                                    │
                                            GeohashIndex.queryNearby()
                                             (radio: 150 m por defecto)
                                                    │
                                         ShouldNotifyUseCase
                                         (cooldown 5 min por zona)
                                                    │
                                    app activa ─▶ AlertBanner en mapa
                                    app fondo  ─▶ Notificación push local
```

---

## Pipeline de datos

El archivo `risk_zones.geojson` se genera con un pipeline Python independiente ubicado en:

```
Desktop/encode/map/data_pipeline/
```

El pipeline descarga los siniestros viales abiertos del GCBA, agrupa incidentes cercanos en zonas con radio configurable, calcula estadísticas por zona (conteos, horario pico, día predominante, modo de víctima) y exporta el GeoJSON al directorio `output/`. Para actualizar los datos en la app, copiar `output/risk_zones.geojson` a `CVP/Resources/`.

---

## Requisitos y compilación

- Xcode 16+ (probado en Xcode 26 beta)
- iOS 17.0+ deployment target
- Swift 6 language mode

```bash
# Clonar
git clone https://github.com/ADRIELCELSOROSALES/MemoriaVial-iOS.git
cd MemoriaVial-iOS

# Abrir en Xcode (SPM resuelve MapLibre automáticamente)
open CVP.xcodeproj
```

Al abrir el proyecto por primera vez, Xcode descarga `maplibre-gl-native-distribution` (~30 MB) vía Swift Package Manager. Requiere conexión a internet en el primer build.

**Permisos requeridos** (declarados en `Info.plist`):
- `NSLocationWhenInUseUsageDescription` — ubicación en uso
- `UNUserNotificationCenter` — notificaciones locales

---

## Tests

```bash
# Desde Xcode: ⌘U
# Desde terminal:
xcodebuild test -scheme CVP -destination 'platform=iOS Simulator,name=iPhone 16'
```

Suites incluidas:

| Suite | Qué verifica |
|---|---|
| `GeohashTests` | Encode/decode/neighbors |
| `GeohashIndexTests` | queryNearby con zonas sintéticas |
| `DistanceUtilsTests` | Haversine y bearing |
| `CoordinateTests` | Conversión a CLLocationCoordinate2D |
| `RiskZoneTests` | Severidad computada, totalCount |
| `SeverityTests` | Colores y etiquetas |
| `RiskZoneMapperTests` | Mapeo DTO → RiskZone, filtro geográfico |
| `GeoJsonLoaderTests` | Decodificación de GeoJSON real e inválido |
| `DetectNearbyZonesUseCaseTests` | Radio y geohash correctos |
| `ShouldNotifyUseCaseTests` | Cooldown de notificaciones |
| `SettingsStoreTests` | Persistencia de preferencias |

---

## Dependencias

| Paquete | Versión | Licencia |
|---|---|---|
| [maplibre-gl-native-distribution](https://github.com/maplibre/maplibre-gl-native-distribution) | 6.26.0 | BSD-2-Clause |

Tiles del mapa: [OpenFreeMap](https://openfreemap.org) (Positron / Dark) — sin API key requerida.

---

## Atribución de datos

**Observatorio de Movilidad y Seguridad Vial**
Gobierno de la Ciudad Autónoma de Buenos Aires
[data.buenosaires.gob.ar](https://data.buenosaires.gob.ar)

Datos de siniestros viales publicados bajo licencia abierta. El procesamiento, agrupación y cálculo de estadísticas por zona es elaboración propia.
