import SwiftUI

@MainActor
struct ZoneDetailSheet: View {
    let zone: RiskZone
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var statsAnimated = false
    @State private var chipsAppeared = false
    @State private var headerBreathe = false
    @State private var headerBounced = false

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                header

                statsSection
                    .scrollTransition { content, phase in
                        content
                            .opacity(phase.isIdentity ? 1 : (reduceMotion ? 1 : 0.6))
                            .scaleEffect(phase.isIdentity ? 1 : (reduceMotion ? 1 : 0.96))
                    }

                contextSection
                    .scrollTransition { content, phase in
                        content
                            .opacity(phase.isIdentity ? 1 : (reduceMotion ? 1 : 0.6))
                            .scaleEffect(phase.isIdentity ? 1 : (reduceMotion ? 1 : 0.96))
                    }

                riskInformationSection
                    .scrollTransition { content, phase in
                        content
                            .opacity(phase.isIdentity ? 1 : (reduceMotion ? 1 : 0.6))
                            .scaleEffect(phase.isIdentity ? 1 : (reduceMotion ? 1 : 0.96))
                    }

                actionsSection
                    .scrollTransition { content, phase in
                        content
                            .opacity(phase.isIdentity ? 1 : (reduceMotion ? 1 : 0.6))
                            .scaleEffect(phase.isIdentity ? 1 : (reduceMotion ? 1 : 0.96))
                    }
            }
            .padding(AppSpacing.md)
            .padding(.bottom, AppSpacing.xl)
        }
        .background(Color.appBackground)
        .accessibilityAddTraits(.isModal)
        .onAppear {
            if reduceMotion {
                headerBreathe = true
                headerBounced = true
                statsAnimated = true
                chipsAppeared = true
            } else {
                headerBreathe = true
                headerBounced = true
                withAnimation(.appEmphasized.delay(0.15)) { statsAnimated = true }
                withAnimation(.appEmphasized.delay(0.3))  { chipsAppeared = true }
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: AppSpacing.sm) {
            AppIconBadge(
                color: zone.severity.color,
                systemImage: zone.severity.systemImageName,
                size: 64
            )
            .symbolEffect(.bounce, options: .nonRepeating, value: headerBounced)
            .scaleEffect(headerBreathe && !reduceMotion ? 1.04 : 1.0)
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 1.8).repeatForever(autoreverses: true),
                value: headerBreathe
            )

            Text("Zona de atención")
                .appText(.headlineLarge)
                .foregroundStyle(.appOnSurface)

            Text(zone.addressLabel)
                .appText(.bodyLarge)
                .foregroundStyle(.appOnSurfaceVariant)
                .multilineTextAlignment(.center)
        }
        .padding(.top, AppSpacing.sm)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Zona de atención: \(zone.addressLabel), severidad \(zone.severity.label)")
    }

    // MARK: - Stats

    private var statsSection: some View {
        HStack(spacing: AppSpacing.xl) {
            AppStatItem(value: zone.crashCount, label: "Siniestros", animated: statsAnimated)

            if zone.graveCount > 0 {
                AppStatItem(
                    value: zone.graveCount,
                    label: "Heridos graves",
                    color: .severityMedium,
                    animated: statsAnimated
                )
            }
            if zone.mortalCount > 0 {
                AppStatItem(
                    value: zone.mortalCount,
                    label: "Víctimas mortales",
                    color: .severityHigh,
                    animated: statsAnimated
                )
            }
            Spacer()
        }
        .padding(AppSpacing.md)
        .background(Color.appSurface)
        .clipShape(AppShapes.large)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(zone.crashCount) siniestros totales")
        .accessibilityCustomContent(
            AccessibilityCustomContentKey("Detalle"),
            "\(zone.graveCount) heridos graves, \(zone.mortalCount) víctimas mortales"
        )
    }

    // MARK: - Context chips

    private var contextSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("Contexto")
                .appText(.titleSmall)
                .foregroundStyle(.appOnSurface)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.sm) {
                    ForEach(Array(contextChips.enumerated()), id: \.offset) { index, chip in
                        AppChip(title: chip.label, systemImage: chip.icon)
                            .opacity(chipsAppeared ? 1 : 0)
                            .offset(x: !chipsAppeared && !reduceMotion ? 20 : 0)
                            .animation(
                                reduceMotion ? nil : .appEmphasized.delay(Double(index) * 0.05),
                                value: chipsAppeared
                            )
                            .accessibilityLabel(chip.label)
                    }
                }
            }
            .scrollClipDisabled()
        }
    }

    private struct ChipData {
        let label: String
        let icon: String
    }

    private var contextChips: [ChipData] {
        var chips: [ChipData] = []
        chips.append(ChipData(label: zone.severity.label, icon: zone.severity.systemImageName))
        if let hr = zone.hourRange {
            chips.append(ChipData(label: "Horario pico: \(hr) hs", icon: "clock.fill"))
        }
        if let wd = zone.weekday {
            chips.append(ChipData(label: wd.capitalized, icon: "calendar"))
        }
        if let vm = zone.victimMode {
            chips.append(ChipData(label: formattedVictimMode(vm), icon: victimModeIcon(vm)))
        }
        if let vt = zone.viaType {
            chips.append(ChipData(label: formattedViaType(vt), icon: "road.lanes"))
        }
        if let commune = zone.commune {
            chips.append(ChipData(label: commune, icon: "mappin.circle"))
        }
        if let period = zone.period {
            chips.append(ChipData(label: "Período: \(period)", icon: "calendar.badge.clock"))
        }
        return chips
    }

    // MARK: - Risk Information

    private var riskInformationSection: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Label("Información de riesgo", systemImage: "chart.bar.doc.horizontal.fill")
                    .appText(.titleSmall)
                    .foregroundStyle(.appOnSurface)

                Text(riskPatternText)
                    .appText(.bodyMedium)
                    .foregroundStyle(.appOnSurfaceVariant)

                Divider()

                Label(safetyAdviceText, systemImage: "checkmark.shield.fill")
                    .appText(.bodySmall)
                    .foregroundStyle(.appOnSurfaceVariant)
            }
        }
    }

    private var riskPatternText: String {
        var parts: [String] = []

        switch zone.severity {
        case .high:
            let v = zone.mortalCount
            var base = "Este punto registra \(v) víctima\(v > 1 ? "s" : "") fatal\(v > 1 ? "es" : "")"
            if zone.graveCount > 0 {
                base += " y \(zone.graveCount) herido\(zone.graveCount > 1 ? "s" : "") grave\(zone.graveCount > 1 ? "s" : "")"
            }
            parts.append(base + ".")
        case .medium:
            let g = zone.graveCount
            parts.append("Se registraron \(g) siniestro\(g > 1 ? "s" : "") con herido\(g > 1 ? "s" : "") grave\(g > 1 ? "s" : "") en esta zona.")
        case .low:
            parts.append("Zona con \(zone.crashCount) siniestros de baja severidad en el período analizado.")
        }

        if let hr = zone.hourRange, let wd = zone.weekday {
            parts.append("El horario de mayor concentración es de \(hr) hs, especialmente los días \(wd).")
        } else if let hr = zone.hourRange {
            parts.append("Mayor concentración de siniestros en el horario de \(hr) hs.")
        } else if let wd = zone.weekday {
            parts.append("Mayor frecuencia los días \(wd).")
        }

        if let vm = zone.victimMode, vm != "SD" {
            parts.append("El modo de traslado más frecuentemente involucrado es \(formattedVictimMode(vm).lowercased()).")
        }

        return parts.joined(separator: " ")
    }

    private var safetyAdviceText: String {
        switch zone.severity {
        case .high:
            return "Reducí la velocidad al mínimo. Evitá distracciones y extremá el cuidado con peatones y ciclistas en este punto."
        case .medium:
            return "Mantené distancia de seguridad aumentada y anticipá maniobras de otros vehículos al acercarte a esta zona."
        case .low:
            return "Conducí con atención sostenida. El nivel bajo registrado no implica ausencia de riesgo vial."
        }
    }

    // MARK: - Actions

    private var actionsSection: some View {
        AppButton(title: "Cerrar", variant: .text) {
            dismiss()
        }
    }

    // MARK: - Formatting helpers

    private func formattedVictimMode(_ raw: String) -> String {
        switch raw.uppercased() {
        case "MOTO":               return "Motocicleta"
        case "AUTO":               return "Automóvil"
        case "PEATON":             return "Peatón"
        case "BICICLETA":          return "Bicicleta"
        case "TRANSPORTE PUBLICO": return "Transporte público"
        case "TAXI":               return "Taxi"
        case "CAMION":             return "Camión"
        case "MOVIL":              return "Móvil policial"
        case "MONOPATIN":          return "Monopatín"
        case "UTILITARIO":         return "Utilitario"
        case "MIXTO":              return "Mixto"
        case "SD":                 return "Sin datos"
        default:                   return raw.capitalized
        }
    }

    private func victimModeIcon(_ raw: String) -> String {
        switch raw.uppercased() {
        case "MOTO", "MONOPATIN": return "bicycle"
        case "AUTO", "TAXI", "UTILITARIO", "MOVIL": return "car.fill"
        case "CAMION":            return "truck.box.fill"
        case "PEATON":            return "figure.walk"
        case "BICICLETA":         return "bicycle"
        case "TRANSPORTE PUBLICO": return "bus.fill"
        default:                  return "car.fill"
        }
    }

    private func formattedViaType(_ raw: String) -> String {
        switch raw.uppercased() {
        case "AVENIDA":      return "Avenida"
        case "CALLE":        return "Calle"
        case "AUTOPISTA":    return "Autopista"
        case "AV. GRAL. PAZ": return "Av. Gral. Paz"
        default:             return raw.capitalized
        }
    }
}

#Preview {
    ZoneDetailSheet(zone: RiskZone(
        id: "1",
        coordinate: Coordinate2D(latitude: -34.6037, longitude: -58.3816),
        crashCount: 45,
        mortalCount: 1,
        graveCount: 2,
        lveCount: 8,
        hourRange: "16-19",
        weekday: "martes",
        viaType: "AVENIDA",
        victimMode: "MOTO",
        commune: "Comuna 1",
        period: "2023",
        addressLabel: "Av. 9 de Julio y Corrientes"
    ))
}
