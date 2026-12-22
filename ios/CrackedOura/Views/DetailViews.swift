import Charts
import SwiftUI

// MARK: - Day Strain Detail View

struct StrainDetailView: View {
    let summary: DaySummary
    var onLogActivity: (() -> Void)? = nil
    var onConfirmDetected: ((DetectedActivityCandidate) -> Void)? = nil
    var onEditActivity: ((ConfirmedActivity) -> Void)? = nil

    private var strain: DayStrainSummary? { summary.dayStrain }
    private var breakdown: DayStrainBreakdown? { strain?.breakdown }

    var body: some View {
        ZStack {
            Theme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    heroHeader
                    if let b = breakdown {
                        workoutVsAmbientCard(b)
                        loadContributionCard(b)
                        hrZonesCard(b)
                        effortBoutsCard(b)
                    } else {
                        emptyInfoCard("Sync your ring to see the full cardiovascular and effort breakdown.")
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Day Strain")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let onLogActivity {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        onLogActivity()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Theme.amber)
                    }
                }
            }
        }
    }

    private var heroHeader: some View {
        let score = strain?.score ?? 0
        let progress = min(1.0, max(0.0, score / 21.0))

        return VStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(Theme.border, lineWidth: 11)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient(colors: [Theme.amber, Theme.rose], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 11, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text(String(format: "%.1f", score))
                        .font(.system(size: 32, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(Theme.textPrimary)
                    Text("/ 21.0")
                        .font(.system(size: 12, weight: .medium).monospacedDigit())
                        .foregroundStyle(Theme.textFaint)
                }
            }
            .frame(width: 118, height: 118)

            Text(strain?.level ?? "Restorative")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.amber)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(Theme.amberSoft))

            HStack(spacing: 20) {
                miniStat("Active Burn", "\(summary.activeKcal) kcal")
                miniStat("Vigorous", String(format: "%.1f min", Double(summary.highIntensitySeconds) / 60.0))
                miniStat("Peak Effort", String(format: "%.1f MET", summary.peakMet))
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .editorialCard(padding: 20)
    }

    private func workoutVsAmbientCard(_ b: DayStrainBreakdown) -> some View {
        let confirmed = summary.activities ?? []
        let detected = summary.detectedActivities ?? []
        let wStrain = b.workoutStrainScore ?? 0
        let aStrain = b.ambientStrainScore ?? (strain?.score ?? 0)
        let wKcal = b.workoutKcal ?? 0
        let aKcal = b.ambientKcal ?? summary.activeKcal
        let wMin = Int((b.workoutMinutes ?? 0).rounded())

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Workout vs Daily Strain")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if let onLogActivity {
                    Button("+ Tag Workout") { onLogActivity() }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.amber)
                }
            }

            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("WORKOUT STRAIN")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.5)
                        .foregroundStyle(Theme.amber)
                    Text(String(format: "%.1f", wStrain))
                        .font(.system(size: 26, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(Theme.textPrimary)
                    Text("\(wKcal) kcal · \(wMin)m")
                        .font(.system(size: 11.5).monospacedDigit())
                        .foregroundStyle(Theme.textMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.amberSoft))

                VStack(alignment: .leading, spacing: 4) {
                    Text("DAILY / AMBIENT")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.5)
                        .foregroundStyle(Theme.textMuted)
                    Text(String(format: "%.1f", aStrain))
                        .font(.system(size: 26, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(Theme.textPrimary)
                    Text("\(aKcal) kcal · everyday")
                        .font(.system(size: 11.5).monospacedDigit())
                        .foregroundStyle(Theme.textMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.surfaceSubtle))
            }

            if !confirmed.isEmpty {
                Divider().overlay(Theme.border)
                VStack(spacing: 10) {
                    ForEach(confirmed) { act in
                        let opt = ActivityTypeOption.forType(act.activityType)
                        Button {
                            onEditActivity?(act)
                        } label: {
                            HStack(spacing: 10) {
                                Text(opt.emoji).font(.system(size: 18))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(act.title)
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundStyle(Theme.textPrimary)
                                    Text("\(act.startDate.formatted(date: .omitted, time: .shortened)) – \(act.endDate.formatted(date: .omitted, time: .shortened)) · \(Int(act.durationMin.rounded()))m · \(act.activeKcal) kcal")
                                        .font(.system(size: 11.5).monospacedDigit())
                                        .foregroundStyle(Theme.textMuted)
                                }
                                Spacer()
                                Text(String(format: "Strain %.1f", act.strainScore))
                                    .font(.system(size: 12, weight: .bold).monospacedDigit())
                                    .foregroundStyle(Theme.amber)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(Theme.amberSoft))
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if !detected.isEmpty, let onConfirmDetected {
                Divider().overlay(Theme.border)
                ForEach(detected) { cand in
                    Button {
                        onConfirmDetected(cand)
                    } label: {
                        HStack {
                            Image(systemName: "sparkles").foregroundStyle(Theme.amber)
                            Text("Confirm \(cand.suggestedTitle) (\(cand.startDate.formatted(date: .omitted, time: .shortened)) · \(Int(cand.durationMin.rounded()))m)")
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Theme.textFaint)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .editorialCard()
    }

    private func loadContributionCard(_ b: DayStrainBreakdown) -> some View {
        let total = max(1.0, b.rawLoad)
        let items: [(String, Double, String, Color)] = [
            ("Active Burn", b.activeKcalLoad, "\(summary.activeKcal) kcal × 0.45", Theme.amber),
            ("Vigorous Effort", b.vigorousLoad, String(format: "%.1f min × 6.5", Double(summary.highIntensitySeconds) / 60.0), Theme.rose),
            ("Cardio HR Zones", b.cardioLoad, "1-min median Z2–Z5 × 3.0", Theme.blue),
            ("Peak Intensity", b.peakMetLoad, String(format: "(%.1f − 3.0) MET × 6", max(3.0, summary.peakMet)), Theme.emerald),
        ]

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("How Strain Is Calculated")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text(String(format: "Load %.0f", b.rawLoad))
                    .font(.system(size: 12, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Theme.textMuted)
            }

            ForEach(items, id: \.0) { title, val, formula, color in
                let pct = min(1.0, max(0.0, val / total))
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text(String(format: "+%.1f (%d%%)", val, Int((pct * 100).rounded())))
                            .font(.system(size: 12, weight: .semibold).monospacedDigit())
                            .foregroundStyle(color)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.surfaceSubtle)
                            Capsule().fill(color)
                                .frame(width: max(4, geo.size.width * pct))
                        }
                    }
                    .frame(height: 6)
                    Text(formula)
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(Theme.textFaint)
                }
            }

            Divider().overlay(Theme.border)
            Text("Logarithmic curve: 21 × ln(1 + load / 45) / ln(46). Early light effort ramps quickly; pushing past 15 requires sustained cardio & vigorous volume.")
                .font(.system(size: 11.5))
                .foregroundStyle(Theme.textMuted)
        }
        .editorialCard()
    }

    private func hrZonesCard(_ b: DayStrainBreakdown) -> some View {
        let z = b.hrZoneMinutes
        let maxHr = Double(b.maxHrEst)
        let totalMin = max(1, z.z1 + z.z2 + z.z3 + z.z4 + z.z5)
        let rows: [(String, String, Int, Color)] = [
            ("Z5 VO2 Max", "\(Int(maxHr * 0.90))+ bpm", z.z5, Theme.rose),
            ("Z4 Threshold", "\(Int(maxHr * 0.80))–\(Int(maxHr * 0.90)) bpm", z.z4, Color(red: 0.96, green: 0.35, blue: 0.25)),
            ("Z3 Tempo", "\(Int(maxHr * 0.70))–\(Int(maxHr * 0.80)) bpm", z.z3, Theme.amber),
            ("Z2 Aerobic", "\(Int(maxHr * 0.60))–\(Int(maxHr * 0.70)) bpm", z.z2, Theme.emerald),
            ("Z1 Recovery", "<\(Int(maxHr * 0.60)) bpm", z.z1, Theme.textFaint),
        ]

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Cardio HR Zones")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("Est Max \(b.maxHrEst) bpm")
                    .font(.system(size: 11.5).monospacedDigit())
                    .foregroundStyle(Theme.textMuted)
            }

            ForEach(rows, id: \.0) { name, range, mins, color in
                let pct = Double(mins) / Double(totalMin)
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(name)
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Text(range)
                            .font(.system(size: 10.5).monospacedDigit())
                            .foregroundStyle(Theme.textFaint)
                    }
                    .frame(width: 96, alignment: .leading)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.surfaceSubtle)
                            if mins > 0 {
                                Capsule().fill(color)
                                    .frame(width: max(6, geo.size.width * pct))
                            }
                        }
                    }
                    .frame(height: 8)

                    Text("\(mins)m")
                        .font(.system(size: 12.5, weight: .semibold).monospacedDigit())
                        .foregroundStyle(Theme.textPrimary)
                        .frame(width: 42, alignment: .trailing)
                }
            }
        }
        .editorialCard()
    }

    private func effortBoutsCard(_ b: DayStrainBreakdown) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Detected Effort & Workout Blocks")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("\(b.effortBouts.count)")
                    .font(.system(size: 12, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Theme.textMuted)
            }

            if b.effortBouts.isEmpty {
                Text("No sustained effort blocks (≥ 2.5 MET for 1+ min) detected yet for this day.")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textMuted)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(b.effortBouts.reversed().enumerated()), id: \.element.id) { idx, bout in
                        if idx > 0 {
                            Divider().overlay(Theme.border).padding(.vertical, 10)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("\(bout.startDate.formatted(date: .omitted, time: .shortened)) – \(bout.endDate.formatted(date: .omitted, time: .shortened))")
                                    .font(.system(size: 13.5, weight: .semibold).monospacedDigit())
                                    .foregroundStyle(Theme.textPrimary)
                                Spacer()
                                Text(String(format: "%.1f min", bout.durationMin))
                                    .font(.system(size: 11.5, weight: .semibold).monospacedDigit())
                                    .foregroundStyle(bout.peakMet >= 5.0 ? Theme.amber : Theme.emerald)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2.5)
                                    .background(Capsule().fill(bout.peakMet >= 5.0 ? Theme.amberSoft : Theme.emeraldSoft))
                            }

                            HStack(spacing: 14) {
                                Text(String(format: "Peak %.1f MET", bout.peakMet))
                                Text(String(format: "Avg %.1f MET", bout.avgMet))
                                Text("\(bout.estKcal) kcal")
                                Text("~\(bout.estSteps) steps")
                            }
                            .font(.system(size: 11.5).monospacedDigit())
                            .foregroundStyle(Theme.textMuted)
                        }
                    }
                }
            }
        }
        .editorialCard()
    }

    private func miniStat(_ label: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(Theme.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textMuted)
        }
    }

    private func emptyInfoCard(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundStyle(Theme.textMuted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .editorialCard()
    }
}

// MARK: - Readiness Detail View

struct ReadinessDetailView: View {
    let summary: DaySummary

    private var readiness: ReadinessSummary? { summary.readiness }

    var body: some View {
        ZStack {
            Theme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    heroHeader
                    factorsCard
                    if let sleep = summary.sleep {
                        overnightRecoveryCard(sleep)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Readiness")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var heroHeader: some View {
        let isCalibrating = readiness?.isCurrentlyCalibrating ?? false
        let calNights = readiness?.baselineDaysAvailable ?? 0
        let remaining = readiness?.daysUntilCalibrated ?? max(0, 7 - calNights)
        let score = readiness?.score ?? 0
        let progress = isCalibrating
            ? min(1.0, max(0.06, Double(calNights) / 7.0))
            : min(1.0, max(0.0, Double(score) / 100.0))

        return VStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(Theme.border, lineWidth: 11)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient(
                            colors: isCalibrating ? [Theme.textMuted, Theme.blue.opacity(0.7)] : [Theme.emerald, Theme.blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 11, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text(isCalibrating ? "\(calNights)/7" : "\(score)")
                        .font(.system(size: 32, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(Theme.textPrimary)
                    Text(isCalibrating ? "sleep nights" : "/ 100")
                        .font(.system(size: 12, weight: .medium).monospacedDigit())
                        .foregroundStyle(Theme.textFaint)
                }
            }
            .frame(width: 118, height: 118)

            Text(isCalibrating ? "Calibrating" : (readiness?.status ?? "Baseline"))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isCalibrating ? Theme.textMuted : Theme.emerald)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(isCalibrating ? Theme.surfaceSubtle : Theme.emeraldSoft))

            if isCalibrating {
                Text("Building your personal 7-night sleep HRV, resting HR & skin temperature baselines (\(remaining) more \(remaining == 1 ? "night" : "nights") to go)\(readiness?.provisionalScore.map { " · Provisional \($0)" } ?? "").")
                    .font(.system(size: 12.5))
                    .foregroundStyle(Theme.textMuted)
                    .multilineTextAlignment(.center)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .editorialCard(padding: 20)
    }

    private var factorsCard: some View {
        let f = readiness?.factors
        let isCalibrating = readiness?.isCurrentlyCalibrating ?? false
        return VStack(alignment: .leading, spacing: 12) {
            Text(isCalibrating ? "Provisional Factors" : "Score Breakdown")
                .font(.system(size: 15.5, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            factorRow(
                title: "Baseline",
                detail: "Starting readiness anchor",
                impact: f?.baseScore ?? 80,
                isBase: true
            )
            Divider().overlay(Theme.border)
            factorRow(
                title: "HRV (RMSSD)",
                detail: summary.hrvRmssd.map { "\($0) ms beat-to-beat variability" } ?? "Awaiting HRV",
                impact: f?.hrvImpact ?? 0
            )
            Divider().overlay(Theme.border)
            factorRow(
                title: "Resting Heart Rate",
                detail: summary.heartRate?.resting.map { "\($0) bpm resting" } ?? "Awaiting HR",
                impact: f?.rhrImpact ?? 0
            )
            Divider().overlay(Theme.border)
            factorRow(
                title: "Skin Temperature",
                detail: summary.latestTemp.map { String(format: "%.1f°F (%.1f°C)", $0.maxF, $0.maxC) } ?? "Awaiting temp",
                impact: f?.tempImpact ?? 0
            )
            Divider().overlay(Theme.border)
            factorRow(
                title: "Sleep Duration",
                detail: summary.sleep.map { "\($0.durationMin / 60)h \($0.durationMin % 60)m tracked" } ?? "No sleep logged yet",
                impact: f?.sleepImpact ?? 0
            )
        }
        .editorialCard()
    }

    private func factorRow(title: String, detail: String, impact: Int, isBase: Bool = false) -> some View {
        let label = isBase ? "\(impact)" : (impact > 0 ? "+\(impact)" : "\(impact)")
        let color: Color = isBase ? Theme.textPrimary : (impact > 0 ? Theme.emerald : (impact < 0 ? Theme.rose : Theme.textMuted))
        let bg: Color = isBase ? Theme.surfaceSubtle : (impact > 0 ? Theme.emeraldSoft : (impact < 0 ? Theme.roseSoft : Theme.surfaceSubtle))

        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(detail)
                    .font(.system(size: 11.5).monospacedDigit())
                    .foregroundStyle(Theme.textMuted)
            }
            Spacer()
            Text(label)
                .font(.system(size: 12.5, weight: .bold).monospacedDigit())
                .foregroundStyle(color)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(bg))
        }
    }

    private func overnightRecoveryCard(_ sleep: SleepSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overnight Recovery Vitals")
                .font(.system(size: 15.5, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 14) {
                recoveryCell("Lowest HR Nadir", sleep.lowestHrBpm.map { "\($0) bpm" } ?? "—", sleep.lowestHrDate.map { $0.formatted(date: .omitted, time: .shortened) })
                recoveryCell("Overnight HRV", sleep.avgHrvMs.map { "\($0) ms" } ?? "—", sleep.peakHrvMs.map { "Peak \($0) ms" })
                recoveryCell("Sleep Score", sleep.score.map { "\($0) / 100" } ?? "—", sleep.scoreStatus)
                recoveryCell("Respiratory Rate", summary.breathAvg.map { String(format: "%.1f /min", $0) } ?? "—", sleep.efficiencyPct.map { "\($0)% efficiency" })
            }
        }
        .editorialCard()
    }

    private func recoveryCell(_ title: String, _ value: String, _ sub: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 11)).foregroundStyle(Theme.textMuted)
            Text(value).font(.system(size: 18, weight: .semibold, design: .rounded).monospacedDigit()).foregroundStyle(Theme.textPrimary)
            if let sub {
                Text(sub).font(.system(size: 11).monospacedDigit()).foregroundStyle(Theme.textFaint)
            }
        }
    }
}

// MARK: - Sleep Detail View

struct SleepDetailView: View {
    let summary: DaySummary
    let onScrubTick: () -> Void

    @State private var selectedPoint: SleepHypnogramPoint?

    private var sleep: SleepSummary? { summary.sleep }

    var body: some View {
        ZStack {
            Theme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    if let sl = sleep {
                        heroHeader(sl)
                        scoreBreakdownCard(sl)
                        if let hypno = sl.hypnogram, hypno.count >= 2 {
                            hypnogramCard(sl, hypno: hypno)
                        }
                        if let vitals = sl.overnightVitals, vitals.count >= 4 {
                            overnightCurvesCard(sl, vitals: vitals)
                        }
                        vitalsGridCard(sl)
                    } else {
                        Text("Wear your ring overnight to unlock Sleep Score, Deep/REM/Light stages, hypnogram, and overnight HRV recovery.")
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.textMuted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .editorialCard()
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Sleep")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func heroHeader(_ sl: SleepSummary) -> some View {
        let score = sl.score ?? 0
        let progress = min(1.0, max(0.0, Double(score) / 100.0))

        return VStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(Theme.border, lineWidth: 11)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient(colors: [Theme.blue, Color(red: 0.35, green: 0.45, blue: 0.95)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 11, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text("\(score)")
                        .font(.system(size: 32, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(Theme.textPrimary)
                    Text("/ 100")
                        .font(.system(size: 12, weight: .medium).monospacedDigit())
                        .foregroundStyle(Theme.textFaint)
                }
            }
            .frame(width: 118, height: 118)

            Text(sl.scoreStatus ?? "Good")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.blue)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(Theme.blueSoft))

            if let bed = sl.bedtimeDate, let wake = sl.wakeDate {
                Text("\(bed.formatted(date: .omitted, time: .shortened)) → \(wake.formatted(date: .omitted, time: .shortened))")
                    .font(.system(size: 13, weight: .medium).monospacedDigit())
                    .foregroundStyle(Theme.textMuted)
            }

            HStack(spacing: 20) {
                miniStat("Total Sleep", formatMin(sl.durationMin))
                miniStat("Efficiency", sl.efficiencyPct.map { "\($0)%" } ?? "—")
                miniStat("Lowest HR", sl.lowestHrBpm.map { "\($0) bpm" } ?? "—")
            }
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .editorialCard(padding: 20)
    }

    private func scoreBreakdownCard(_ sl: SleepSummary) -> some View {
        let dur = max(1, sl.durationMin)
        let eff = sl.efficiencyPct ?? 85
        let rest = sl.restfulnessPct ?? 80
        let lat = sl.latencyMin ?? 10
        let deepPct = Double(sl.phases.deep) / Double(dur)
        let remPct = Double(sl.phases.rem) / Double(dur)

        let durPts = min(1.0, Double(dur) / 450.0) * 35.0
        let effPts = min(1.0, Double(eff) / 92.0) * 20.0
        let deepPts = min(1.0, deepPct / 0.18) * 15.0
        let remPts = min(1.0, remPct / 0.22) * 15.0
        let restPts = (Double(rest) / 100.0) * 10.0
        let latPts: Double = (lat >= 5 && lat <= 25) ? 5.0 : 3.0

        let rows: [(String, String, Double, Double, Color)] = [
            ("Total Sleep", "\(formatMin(sl.durationMin)) (target 7h 30m)", durPts, 35, Theme.blue),
            ("Efficiency", "\(eff)% time asleep in bed", effPts, 20, Theme.emerald),
            ("Deep Sleep", "\(formatMin(sl.phases.deep)) (\(Int((deepPct * 100).rounded()))%)", deepPts, 15, Color(red: 0.12, green: 0.23, blue: 0.54)),
            ("REM Sleep", "\(formatMin(sl.phases.rem)) (\(Int((remPct * 100).rounded()))%)", remPts, 15, Theme.blue),
            ("Restfulness", "\(rest)% calm stillness", restPts, 10, Theme.emerald),
            ("Latency", "\(lat)m to fall asleep", latPts, 5, Theme.amber),
        ]

        return VStack(alignment: .leading, spacing: 12) {
            Text("Score Contributors")
                .font(.system(size: 15.5, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            ForEach(rows, id: \.0) { title, detail, earned, maxPts, color in
                let frac = min(1.0, max(0.0, earned / maxPts))
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text(String(format: "%.0f / %.0f", earned, maxPts))
                            .font(.system(size: 12, weight: .semibold).monospacedDigit())
                            .foregroundStyle(color)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.surfaceSubtle)
                            Capsule().fill(color).frame(width: max(4, geo.size.width * frac))
                        }
                    }
                    .frame(height: 6)
                    Text(detail)
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(Theme.textFaint)
                }
            }
        }
        .editorialCard()
    }

    private func hypnogramCard(_ sl: SleepSummary, hypno: [SleepHypnogramPoint]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Sleep Stages Hypnogram")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if let sel = selectedPoint {
                    Text("\(sel.stageLabel) · \(sel.date.formatted(date: .omitted, time: .shortened))")
                        .font(.system(size: 12, weight: .semibold).monospacedDigit())
                        .foregroundStyle(stageColor(sel.stage))
                } else {
                    Text("5m epochs")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.textMuted)
                }
            }

            Chart(hypno) { pt in
                RectangleMark(
                    xStart: .value("Start", pt.date),
                    xEnd: .value("End", pt.date.addingTimeInterval(300)),
                    yStart: .value("Low", Double(pt.stageRank) - 0.34),
                    yEnd: .value("High", Double(pt.stageRank) + 0.34)
                )
                .cornerRadius(3)
                .foregroundStyle(stageColor(pt.stage))

                if let sel = selectedPoint, sel.id == pt.id {
                    RuleMark(x: .value("Time", pt.date.addingTimeInterval(150)))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .foregroundStyle(Theme.textMuted.opacity(0.6))
                }
            }
            .chartYScale(domain: -0.6...3.6)
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 1, 2, 3]) { val in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.6, dash: [2, 3]))
                        .foregroundStyle(Theme.border)
                    AxisValueLabel {
                        if let idx = val.as(Int.self) {
                            Text(["Deep", "Light", "REM", "Awake"][max(0, min(3, idx))])
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(Theme.textMuted)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) {
                    AxisValueLabel(format: .dateTime.hour().minute())
                        .font(.system(size: 10.5).monospacedDigit())
                        .foregroundStyle(Theme.textMuted)
                }
            }
            .chartOverlay { proxy in
                GeometryReader { geo in
                    Rectangle().fill(.clear).contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    guard let plotFrame = proxy.plotFrame else { return }
                                    let xPos = value.location.x - geo[plotFrame].origin.x
                                    if let date: Date = proxy.value(atX: xPos),
                                       let nearest = hypno.min(by: { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }) {
                                        if selectedPoint?.id != nearest.id {
                                            selectedPoint = nearest
                                            onScrubTick()
                                        }
                                    }
                                }
                                .onEnded { _ in selectedPoint = nil }
                        )
                }
            }
            .frame(height: 155)

            HStack {
                stagePill("Deep", sl.phases.deep, stageColor("deep"))
                Spacer(minLength: 0)
                stagePill("REM", sl.phases.rem, stageColor("rem"))
                Spacer(minLength: 0)
                stagePill("Light", sl.phases.light, stageColor("light"))
                Spacer(minLength: 0)
                stagePill("Awake", sl.phases.awake, stageColor("awake"))
            }
        }
        .editorialCard()
    }

    private func overnightCurvesCard(_ sl: SleepSummary, vitals: [OvernightVitalPoint]) -> some View {
        let minHr = max(35, (vitals.map(\.bpm).min() ?? 45) - 4)
        let maxHr = (vitals.map(\.bpm).max() ?? 75) + 4
        let minHrv = max(10, (vitals.map(\.hrv).min() ?? 30) - 10)
        let maxHrv = (vitals.map(\.hrv).max() ?? 100) + 10

        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Overnight Heart Rate")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    if let low = sl.lowestHrBpm {
                        Text("Nadir \(low) bpm\(sl.lowestHrDate.map { " · \($0.formatted(date: .omitted, time: .shortened))" } ?? "")")
                            .font(.system(size: 11.5, weight: .medium).monospacedDigit())
                            .foregroundStyle(Theme.rose)
                    }
                }
                Chart(vitals) { v in
                    LineMark(x: .value("Time", v.date), y: .value("BPM", v.bpm))
                        .interpolationMethod(.catmullRom)
                        .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
                        .foregroundStyle(Theme.rose)
                }
                .chartYScale(domain: minHr...max(minHr + 10, maxHr))
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) {
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.6, dash: [3, 3])).foregroundStyle(Theme.border)
                        AxisValueLabel().font(.system(size: 10).monospacedDigit()).foregroundStyle(Theme.textMuted)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) {
                        AxisValueLabel(format: .dateTime.hour().minute()).font(.system(size: 10).monospacedDigit()).foregroundStyle(Theme.textMuted)
                    }
                }
                .frame(height: 105)
            }

            Divider().overlay(Theme.border)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Overnight HRV (RMSSD)")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    if let avg = sl.avgHrvMs {
                        Text("Avg \(avg) ms\(sl.peakHrvMs.map { " · Peak \($0) ms" } ?? "")")
                            .font(.system(size: 11.5, weight: .medium).monospacedDigit())
                            .foregroundStyle(Theme.blue)
                    }
                }
                Chart(vitals) { v in
                    AreaMark(
                        x: .value("Time", v.date),
                        yStart: .value("Base", minHrv),
                        yEnd: .value("HRV", v.hrv)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Theme.blue.opacity(0.14))

                    LineMark(x: .value("Time", v.date), y: .value("HRV", v.hrv))
                        .interpolationMethod(.catmullRom)
                        .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
                        .foregroundStyle(Theme.blue)
                }
                .chartYScale(domain: minHrv...max(minHrv + 20, maxHrv))
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) {
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.6, dash: [3, 3])).foregroundStyle(Theme.border)
                        AxisValueLabel().font(.system(size: 10).monospacedDigit()).foregroundStyle(Theme.textMuted)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) {
                        AxisValueLabel(format: .dateTime.hour().minute()).font(.system(size: 10).monospacedDigit()).foregroundStyle(Theme.textMuted)
                    }
                }
                .frame(height: 105)
            }
        }
        .editorialCard()
    }

    private func vitalsGridCard(_ sl: SleepSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overnight Vitals")
                .font(.system(size: 15.5, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 14) {
                vitalCell("Time in Bed", sl.timeInBedMin.map { formatMin($0) } ?? "—")
                vitalCell("Sleep Latency", sl.latencyMin.map { "\($0) min" } ?? "—")
                vitalCell("Restfulness", sl.restfulnessPct.map { "\($0)%" } ?? "—")
                vitalCell("Respiratory Rate", summary.breathAvg.map { String(format: "%.1f /min", $0) } ?? "—")
                vitalCell("Avg Overnight HR", sl.avgHrBpm.map { "\($0) bpm" } ?? "—")
                vitalCell("Blood Oxygen", summary.spo2Avg.map { String(format: "%.1f%%", $0) } ?? "—")
            }
        }
        .editorialCard()
    }

    private func miniStat(_ label: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(Theme.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textMuted)
        }
    }

    private func vitalCell(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 11)).foregroundStyle(Theme.textMuted)
            Text(value).font(.system(size: 17, weight: .semibold, design: .rounded).monospacedDigit()).foregroundStyle(Theme.textPrimary)
        }
    }

    private func stagePill(_ label: String, _ mins: Int, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Circle().fill(color).frame(width: 7, height: 7)
                Text(label).font(.system(size: 10.5, weight: .medium)).foregroundStyle(Theme.textMuted)
            }
            Text(formatMin(mins))
                .font(.system(size: 12.5, weight: .semibold).monospacedDigit())
                .foregroundStyle(Theme.textPrimary)
        }
    }

    private func stageColor(_ stage: String) -> Color {
        switch stage {
        case "deep": return Color(red: 0.12, green: 0.23, blue: 0.54)
        case "rem": return Theme.blue
        case "light": return Color(red: 0.38, green: 0.65, blue: 0.98)
        default: return Theme.textFaint
        }
    }

    private func formatMin(_ mins: Int) -> String {
        mins >= 60 ? "\(mins / 60)h \(mins % 60)m" : "\(mins)m"
    }
}

// MARK: - Heart Rate Detail View (Full-Day Scrubbable Timeline)

struct HeartRateDetailView: View {
    let summary: DaySummary
    let onScrubTick: () -> Void

    private enum RangeFilter: String, CaseIterable, Identifiable {
        case fullDay = "Full Day"
        case awake = "Awake"
        case sleep = "Sleep"
        var id: String { rawValue }
    }

    private struct TimelinePoint: Identifiable, Equatable {
        let id: Double
        let date: Date
        let bpm: Int
        let min: Int
        let max: Int
        let beats: Int
        let segment: Int
    }

    private struct HourBucket: Identifiable, Equatable {
        let id: Int // hour start epoch sec
        let hourDate: Date
        let avgBpm: Int
        let minBpm: Int
        let maxBpm: Int
        let peakPoint: TimelinePoint
        let isSleepHour: Bool
    }

    @State private var rangeFilter: RangeFilter = .fullDay
    @State private var scrubbedPoint: TimelinePoint?

    private var hr: HeartRateSummary? { summary.heartRate }
    private var maxHrEst: Double { Double(summary.dayStrain?.breakdown?.maxHrEst ?? 186) }
    private var zoneRhr: Double { Double(hr?.resting ?? hr?.min ?? 52) }
    private var hrr: Double { max(60.0, maxHrEst - zoneRhr) }

    private var hasSleepWindow: Bool {
        summary.sleep?.bedtimeDate != nil && summary.sleep?.wakeDate != nil
    }

    private var availableFilters: [RangeFilter] {
        hasSleepWindow ? [.fullDay, .awake, .sleep] : [.fullDay]
    }

    private func isInSleep(_ date: Date) -> Bool {
        if let bed = summary.sleep?.bedtimeDate, let wake = summary.sleep?.wakeDate,
           date >= bed && date <= wake {
            return true
        }
        return false
    }

    private func matchingActivity(for date: Date) -> ConfirmedActivity? {
        (summary.activities ?? []).first { date >= $0.startDate && date <= $0.endDate }
    }

    private var filteredPoints: [TimelinePoint] {
        guard let raw = hr?.series, !raw.isEmpty else { return [] }
        let sorted = raw.sorted { $0.ts < $1.ts }
        let filtered: [HeartRatePoint]
        switch rangeFilter {
        case .fullDay:
            filtered = sorted
        case .sleep:
            filtered = sorted.filter { isInSleep($0.date) }
        case .awake:
            filtered = sorted.filter { !isInSleep($0.date) }
        }

        var out: [TimelinePoint] = []
        out.reserveCapacity(filtered.count)
        var seg = 0
        var prevTs: Double? = nil
        for pt in filtered {
            if let prev = prevTs, pt.ts - prev > 25 * 60 * 1000 {
                seg += 1
            }
            out.append(
                TimelinePoint(
                    id: pt.ts,
                    date: pt.date,
                    bpm: pt.bpm,
                    min: pt.min,
                    max: pt.max,
                    beats: pt.beats,
                    segment: seg
                )
            )
            prevTs = pt.ts
        }
        return out
    }

    private var hourlyBuckets: [HourBucket] {
        let pts = filteredPoints
        guard !pts.isEmpty else { return [] }
        let cal = Calendar.current
        let grouped = Dictionary(grouping: pts) { pt -> Int in
            let comps = cal.dateComponents([.year, .month, .day, .hour], from: pt.date)
            let start = cal.date(from: comps) ?? pt.date
            return Int(start.timeIntervalSince1970)
        }
        return grouped.keys.sorted().compactMap { key in
            guard let items = grouped[key], !items.isEmpty else { return nil }
            let totalW = items.reduce(0) { $0 + max(1, $1.beats) }
            let weighted = items.reduce(0) { $0 + $1.bpm * max(1, $1.beats) }
            let avg = Int((Double(weighted) / Double(max(1, totalW))).rounded())
            let minV = items.map(\.min).min() ?? avg
            let maxV = items.map(\.max).max() ?? avg
            let peak = items.max(by: { $0.bpm < $1.bpm }) ?? items[0]
            let sleepCount = items.filter { isInSleep($0.date) }.count
            return HourBucket(
                id: key,
                hourDate: Date(timeIntervalSince1970: TimeInterval(key)),
                avgBpm: avg,
                minBpm: minV,
                maxBpm: maxV,
                peakPoint: peak,
                isSleepHour: sleepCount > items.count / 2
            )
        }
    }

    private func contextBadge(for pt: TimelinePoint) -> (label: String, fg: Color, bg: Color) {
        if let act = matchingActivity(for: pt.date) {
            let opt = ActivityTypeOption.forType(act.activityType)
            return ("\(opt.emoji) \(act.title)", Color.indigo, Color.indigo.opacity(0.12))
        }
        if isInSleep(pt.date) {
            return ("Sleep", Theme.blue, Theme.blueSoft)
        }
        let pct = (Double(pt.bpm) - zoneRhr) / hrr
        if pct >= 0.85 { return ("Z5 VO2 Max", Theme.rose, Theme.roseSoft) }
        if pct >= 0.70 { return ("Z4 Threshold", Color(red: 0.96, green: 0.35, blue: 0.25), Theme.roseSoft) }
        if pct >= 0.60 { return ("Z3 Tempo", Theme.amber, Theme.amberSoft) }
        if pct >= 0.50 { return ("Z2 Aerobic", Theme.emerald, Theme.emeraldSoft) }
        return ("Z1 Rest", Theme.textMuted, Theme.surfaceSubtle)
    }

    var body: some View {
        ZStack {
            Theme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    if let hr {
                        if availableFilters.count > 1 {
                            filterPicker
                        }
                        scrubTimelineCard(hr)
                        vitalsBreakdownCard(hr)
                        if let breakdown = summary.dayStrain?.breakdown {
                            hrZonesCard(breakdown)
                        }
                        if !hourlyBuckets.isEmpty {
                            hourlyBreakdownCard
                        }
                    } else {
                        Text("Heart rate readings appear automatically as your ring samples optical PPG throughout the day and night.")
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.textMuted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .editorialCard()
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Heart Rate")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var filterPicker: some View {
        HStack(spacing: 4) {
            ForEach(availableFilters) { filter in
                Button {
                    guard rangeFilter != filter else { return }
                    withAnimation(.snappy(duration: 0.22)) {
                        rangeFilter = filter
                        scrubbedPoint = nil
                    }
                    onScrubTick()
                } label: {
                    Text(filter.rawValue)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(rangeFilter == filter ? Theme.surface : Theme.textMuted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(rangeFilter == filter ? Theme.textPrimary : Color.clear)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(Theme.surface)
                .overlay(Capsule().strokeBorder(Theme.border, lineWidth: 1))
        )
    }

    private func scrubTimelineCard(_ hr: HeartRateSummary) -> some View {
        let points = filteredPoints
        let segmentCounts = Dictionary(grouping: points, by: \.segment).mapValues(\.count)

        let windowMinBpm = points.map(\.min).min() ?? hr.min
        let windowMaxBpm = points.map(\.max).max() ?? hr.max
        let windowAvgBpm: Int = {
            guard !points.isEmpty else { return hr.avg }
            let sum = points.reduce(0) { $0 + $1.bpm }
            return Int((Double(sum) / Double(points.count)).rounded())
        }()

        let yMin = max(35, (windowMinBpm - 8) / 10 * 10)
        let yMax = min(215, (windowMaxBpm + 14) / 10 * 10)
        let domainMin = points.first?.date ?? Date()
        let domainMax = max(domainMin.addingTimeInterval(600), points.last?.date ?? Date())

        let visibleActivities = (summary.activities ?? []).filter { $0.endDate >= domainMin && $0.startDate <= domainMax }
        let visibleDetected = (summary.detectedActivities ?? []).filter { $0.endDate >= domainMin && $0.startDate <= domainMax }

        return VStack(alignment: .leading, spacing: 14) {
            // Fixed-height live readout header (zero layout shift during scrubbing)
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .center) {
                    if let sel = scrubbedPoint {
                        let badge = contextBadge(for: sel)
                        Text(sel.date.formatted(date: .omitted, time: .shortened))
                            .font(.system(size: 13, weight: .semibold).monospacedDigit())
                            .foregroundStyle(Theme.rose)
                        Spacer()
                        Text(badge.label)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(badge.fg)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3.5)
                            .background(Capsule().fill(badge.bg))
                    } else {
                        Text(rangeFilter == .fullDay ? "FULL DAY RANGE" : "\(rangeFilter.rawValue.uppercased()) RANGE")
                            .font(.system(size: 10.5, weight: .bold))
                            .tracking(0.6)
                            .foregroundStyle(Theme.textMuted)
                        Spacer()
                        Text("Drag to scrub")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(Theme.textFaint)
                    }
                }

                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    if let sel = scrubbedPoint {
                        Text("\(sel.bpm)")
                            .font(.system(size: 36, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundStyle(Theme.textPrimary)
                        Text("bpm")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Theme.textMuted)
                        Spacer()
                        if sel.min != sel.max {
                            Text("Range \(sel.min)–\(sel.max) bpm")
                                .font(.system(size: 12.5, weight: .medium).monospacedDigit())
                                .foregroundStyle(Theme.textMuted)
                        } else {
                            Text("\(sel.beats) \(sel.beats == 1 ? "sample" : "beats")")
                                .font(.system(size: 12.5, weight: .medium).monospacedDigit())
                                .foregroundStyle(Theme.textMuted)
                        }
                    } else {
                        Text("\(windowMinBpm)–\(windowMaxBpm)")
                            .font(.system(size: 36, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundStyle(Theme.textPrimary)
                        Text("bpm")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Theme.textMuted)
                        Spacer()
                        Text("Avg \(windowAvgBpm) bpm")
                            .font(.system(size: 13, weight: .semibold).monospacedDigit())
                            .foregroundStyle(Theme.rose)
                    }
                }
            }
            .frame(height: 68, alignment: .topLeading)

            if !points.isEmpty {
                Chart {
                    if rangeFilter != .awake,
                       let sl = summary.sleep, let bed = sl.bedtimeDate, let wake = sl.wakeDate,
                       wake >= domainMin && bed <= domainMax {
                        RectangleMark(
                            xStart: .value("Start", max(domainMin, bed)),
                            xEnd: .value("End", min(domainMax, wake))
                        )
                        .foregroundStyle(Theme.blue.opacity(0.08))
                    }

                    ForEach(visibleDetected) { cand in
                        RectangleMark(
                            xStart: .value("Start", max(domainMin, cand.startDate)),
                            xEnd: .value("End", min(domainMax, cand.endDate))
                        )
                        .foregroundStyle(Theme.amber.opacity(0.11))
                    }

                    ForEach(visibleActivities) { act in
                        let opt = ActivityTypeOption.forType(act.activityType)
                        RectangleMark(
                            xStart: .value("Start", max(domainMin, act.startDate)),
                            xEnd: .value("End", min(domainMax, act.endDate))
                        )
                        .foregroundStyle(Color.indigo.opacity(0.12))
                        .annotation(position: .top, alignment: .center, spacing: 2) {
                            Text("\(opt.emoji) \(act.title)")
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundStyle(Color.indigo)
                                .lineLimit(1)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.indigo.opacity(0.14)))
                        }
                    }

                    if let rhr = hr.resting {
                        RuleMark(y: .value("Resting HR", rhr))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            .foregroundStyle(Theme.textFaint.opacity(0.75))
                            .annotation(position: .top, alignment: .trailing, spacing: 2) {
                                Text("RHR \(rhr)")
                                    .font(.system(size: 9.5, weight: .semibold).monospacedDigit())
                                    .foregroundStyle(Theme.textMuted)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .background(Capsule().fill(Theme.surface.opacity(0.85)))
                            }
                    }

                    ForEach(points) { pt in
                        if (segmentCounts[pt.segment] ?? 0) >= 2 {
                            AreaMark(
                                x: .value("Time", pt.date),
                                yStart: .value("Min", pt.min),
                                yEnd: .value("Max", pt.max),
                                series: .value("Segment", pt.segment)
                            )
                            .interpolationMethod(.monotone)
                            .foregroundStyle(Theme.rose.opacity(0.14))

                            LineMark(
                                x: .value("Time", pt.date),
                                y: .value("BPM", pt.bpm),
                                series: .value("Segment", pt.segment)
                            )
                            .interpolationMethod(.monotone)
                            .lineStyle(StrokeStyle(lineWidth: 2.0, lineCap: .round))
                            .foregroundStyle(Theme.rose)
                        } else {
                            PointMark(x: .value("Time", pt.date), y: .value("BPM", pt.bpm))
                                .symbolSize(28)
                                .foregroundStyle(Theme.rose)
                        }
                    }

                    if let sel = scrubbedPoint {
                        RuleMark(x: .value("Scrub", sel.date))
                            .lineStyle(StrokeStyle(lineWidth: 1.2, dash: [3, 3]))
                            .foregroundStyle(Theme.rose.opacity(0.65))

                        PointMark(x: .value("Scrub", sel.date), y: .value("Scrub BPM", sel.bpm))
                            .symbolSize(130)
                            .foregroundStyle(Theme.rose.opacity(0.22))

                        PointMark(x: .value("Scrub", sel.date), y: .value("Scrub BPM", sel.bpm))
                            .symbolSize(48)
                            .foregroundStyle(Theme.rose)
                    }
                }
                .chartXScale(domain: domainMin...domainMax)
                .chartYScale(domain: yMin...max(yMin + 20, yMax))
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 5)) {
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.7, dash: [3, 3]))
                            .foregroundStyle(Theme.border)
                        AxisValueLabel()
                            .font(.system(size: 11).monospacedDigit())
                            .foregroundStyle(Theme.textMuted)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 5)) {
                        AxisValueLabel(format: .dateTime.hour().minute())
                            .font(.system(size: 10.5).monospacedDigit())
                            .foregroundStyle(Theme.textMuted)
                    }
                }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        Rectangle().fill(.clear).contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        guard let plotFrame = proxy.plotFrame else { return }
                                        let frame = geo[plotFrame]
                                        let xPos = min(max(0, value.location.x - frame.origin.x), frame.width)
                                        if let date: Date = proxy.value(atX: xPos),
                                           let nearest = points.min(by: { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }) {
                                            if scrubbedPoint?.id != nearest.id {
                                                scrubbedPoint = nearest
                                                onScrubTick()
                                            }
                                        }
                                    }
                                    .onEnded { _ in
                                        scrubbedPoint = nil
                                    }
                            )
                    }
                }
                .frame(height: 265)

                // Coverage & legend footer
                HStack(spacing: 12) {
                    if let first = points.first?.date, let last = points.last?.date {
                        Text("\(first.formatted(date: .omitted, time: .shortened)) → \(last.formatted(date: .omitted, time: .shortened)) · \(points.count)m")
                            .font(.system(size: 11).monospacedDigit())
                            .foregroundStyle(Theme.textFaint)
                    }
                    Spacer()
                    if hasSleepWindow && rangeFilter != .awake {
                        HStack(spacing: 4) {
                            Circle().fill(Theme.blue.opacity(0.5)).frame(width: 6, height: 6)
                            Text("Sleep")
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(Theme.textFaint)
                        }
                    }
                    if !visibleActivities.isEmpty {
                        HStack(spacing: 4) {
                            Circle().fill(Color.indigo.opacity(0.6)).frame(width: 6, height: 6)
                            Text("Workout")
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(Theme.textFaint)
                        }
                    }
                }
            } else {
                Text("No heart rate readings in this window.")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 24)
            }
        }
        .editorialCard()
    }

    private func vitalsBreakdownCard(_ hr: HeartRateSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Daily Heart Rate Summary")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("\(hr.beatCount.formatted()) beats")
                    .font(.system(size: 11.5).monospacedDigit())
                    .foregroundStyle(Theme.textMuted)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 14) {
                statCell("Resting", hr.resting.map { "\($0)" } ?? "—", "bpm")
                statCell("Awake Avg", hr.awakeAvg.map { "\($0)" } ?? "—", "bpm")
                statCell("Sleep Avg", hr.sleepAvg.map { "\($0)" } ?? "—", "bpm")
                statCell("Daily Avg", "\(hr.avg)", "bpm")
                statCell("Lowest", "\(hr.min)", "bpm")
                statCell("Peak", "\(hr.max)", "bpm")
            }
        }
        .editorialCard()
    }

    private func hrZonesCard(_ b: DayStrainBreakdown) -> some View {
        let z = b.hrZoneMinutes
        let totalMin = max(1, z.z1 + z.z2 + z.z3 + z.z4 + z.z5)
        let z2Lo = Int((zoneRhr + hrr * 0.50).rounded())
        let z3Lo = Int((zoneRhr + hrr * 0.60).rounded())
        let z4Lo = Int((zoneRhr + hrr * 0.70).rounded())
        let z5Lo = Int((zoneRhr + hrr * 0.85).rounded())
        let rows: [(String, String, Int, Color)] = [
            ("Z5 VO2 Max", "\(z5Lo)+ bpm", z.z5, Theme.rose),
            ("Z4 Threshold", "\(z4Lo)–\(z5Lo) bpm", z.z4, Color(red: 0.96, green: 0.35, blue: 0.25)),
            ("Z3 Tempo", "\(z3Lo)–\(z4Lo) bpm", z.z3, Theme.amber),
            ("Z2 Aerobic", "\(z2Lo)–\(z3Lo) bpm", z.z2, Theme.emerald),
            ("Z1 Recovery", "<\(z2Lo) bpm", z.z1, Theme.textFaint),
        ]

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Awake Cardio Zones")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("HRR · Max \(b.maxHrEst)")
                    .font(.system(size: 11.5).monospacedDigit())
                    .foregroundStyle(Theme.textMuted)
            }

            ForEach(rows, id: \.0) { name, range, mins, color in
                let pct = Double(mins) / Double(totalMin)
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(name)
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Text(range)
                            .font(.system(size: 10.5).monospacedDigit())
                            .foregroundStyle(Theme.textFaint)
                    }
                    .frame(width: 96, alignment: .leading)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.surfaceSubtle)
                            if mins > 0 {
                                Capsule().fill(color)
                                    .frame(width: max(6, geo.size.width * pct))
                            }
                        }
                    }
                    .frame(height: 8)

                    Text("\(mins)m")
                        .font(.system(size: 12.5, weight: .semibold).monospacedDigit())
                        .foregroundStyle(Theme.textPrimary)
                        .frame(width: 42, alignment: .trailing)
                }
            }
        }
        .editorialCard()
    }

    private var hourlyBreakdownCard: some View {
        let buckets = hourlyBuckets
        let globalMin = Double(buckets.map(\.minBpm).min() ?? 45)
        let globalMax = Double(max(Int(globalMin) + 20, buckets.map(\.maxBpm).max() ?? 140))
        let span = max(1.0, globalMax - globalMin)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Hourly Range")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("Tap hour to inspect peak")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textFaint)
            }

            VStack(spacing: 9) {
                ForEach(buckets) { bucket in
                    let startFrac = max(0, min(1, (Double(bucket.minBpm) - globalMin) / span))
                    let endFrac = max(startFrac, min(1, (Double(bucket.maxBpm) - globalMin) / span))
                    let avgFrac = max(0, min(1, (Double(bucket.avgBpm) - globalMin) / span))
                    let barColor = bucket.isSleepHour ? Theme.blue : Theme.rose

                    Button {
                        scrubbedPoint = bucket.peakPoint
                        onScrubTick()
                    } label: {
                        HStack(spacing: 10) {
                            Text(bucket.hourDate.formatted(.dateTime.hour()))
                                .font(.system(size: 11.5, weight: .semibold).monospacedDigit())
                                .foregroundStyle(Theme.textMuted)
                                .frame(width: 42, alignment: .leading)

                            GeometryReader { geo in
                                let w = geo.size.width
                                let x0 = w * startFrac
                                let barW = max(6, w * (endFrac - startFrac))
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(Theme.surfaceSubtle)
                                        .frame(height: 6)

                                    Capsule()
                                        .fill(barColor.opacity(0.32))
                                        .frame(width: barW, height: 6)
                                        .offset(x: x0)

                                    Circle()
                                        .fill(barColor)
                                        .frame(width: 8, height: 8)
                                        .offset(x: max(0, min(w - 8, w * avgFrac - 4)))
                                }
                                .frame(maxHeight: .infinity, alignment: .center)
                            }
                            .frame(height: 14)

                            Text("\(bucket.minBpm)–\(bucket.maxBpm)")
                                .font(.system(size: 11.5, weight: .medium).monospacedDigit())
                                .foregroundStyle(Theme.textPrimary)
                                .frame(width: 56, alignment: .trailing)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .editorialCard()
    }

    private func statCell(_ title: String, _ value: String, _ unit: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textMuted)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 19, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundStyle(Theme.textPrimary)
                if value != "—" {
                    Text(unit)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.textFaint)
                }
            }
        }
    }
}

// MARK: - Customize Dashboard Layout Sheet

struct CustomizeLayoutSheet: View {
    @Binding var layout: DashboardLayoutConfig
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(layout.sectionOrder) { section in
                        HStack(spacing: 12) {
                            Image(systemName: section.icon)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Theme.textMuted)
                                .frame(width: 22)
                            Toggle(
                                section.title,
                                isOn: Binding(
                                    get: { !layout.hiddenSections.contains(section) },
                                    set: { isOn in
                                        if isOn { layout.hiddenSections.remove(section) }
                                        else { layout.hiddenSections.insert(section) }
                                        layout.save()
                                    }
                                )
                            )
                            .tint(Theme.emerald)
                        }
                    }
                    .onMove { indices, newOffset in
                        layout.sectionOrder.move(fromOffsets: indices, toOffset: newOffset)
                        layout.save()
                    }
                } header: {
                    Text("Dashboard Sections (Drag to Reorder)")
                }

                Section {
                    ForEach(layout.kpiOrder) { kpi in
                        Toggle(
                            kpi.title,
                            isOn: Binding(
                                get: { !layout.hiddenKPIs.contains(kpi) },
                                set: { isOn in
                                    if isOn { layout.hiddenKPIs.remove(kpi) }
                                    else { layout.hiddenKPIs.insert(kpi) }
                                    layout.save()
                                }
                            )
                        )
                        .tint(Theme.emerald)
                    }
                    .onMove { indices, newOffset in
                        layout.kpiOrder.move(fromOffsets: indices, toOffset: newOffset)
                        layout.save()
                    }
                } header: {
                    Text("Daily Vitals Cards (Drag to Reorder)")
                }

                Section {
                    Button(role: .destructive) {
                        layout = .default
                        layout.save()
                    } label: {
                        Text("Reset to Default Layout")
                    }
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("Customize Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
