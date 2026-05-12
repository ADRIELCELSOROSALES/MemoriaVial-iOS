# Memoria Vial — iOS

App de seguridad vial para Buenos Aires. Muestra zonas con historial registrado de siniestros sobre un mapa interactivo para que conductores y peatones circulen más atentos.

Trabaja con datos públicos del Observatorio de Movilidad y Seguridad Vial de CABA.

## Stack tecnológico

- Swift 6 · iOS 17.0+
- SwiftUI + Observation framework (`@Observable`)
- Swift Concurrency (async/await, actors)
- MapLibre Native iOS
- CoreLocation · UserNotifications
- Swift Testing · OSLog

## Requisitos

- Xcode 16 o superior
- iOS 17.0 como deployment target
- Cuenta de Apple Developer para correr en dispositivo físico

## Cómo abrir y compilar

1. Abrir `CVP.xcodeproj` en Xcode
2. Seleccionar target **CVP** y un simulador iPhone
3. `⌘R` para compilar y correr

Al abrir por primera vez, Xcode descargará las dependencias de Swift Package Manager automáticamente (requiere internet).

## Referencia Android

La versión Android del mismo producto está en:
`/Users/adrielcelsorosales/AndroidStudioProjects/BuenViaje`

Ambas apps comparten el mismo archivo de datos (`risk_zones.geojson`) generado por el pipeline Python en `/Users/adrielcelsorosales/Desktop/encode/map`.

## Atribución de datos

Datos: Observatorio de Movilidad y Seguridad Vial — Gobierno de la Ciudad de Buenos Aires.
