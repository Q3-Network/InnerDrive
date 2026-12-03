import SwiftUI

struct OnboardingDisciplineJourneyScreen: View {
    let onFinish: () -> Void
    @State private var currentStepIndex = 0

    var body: some View {
        GeometryReader { proxy in
            let steps = OnboardingJourneyStepCatalog.orderedSteps
            let illustrationHeight = min(280, max(140, proxy.size.height * 0.36))
            VStack(spacing: 0) {
                TabView(selection: $currentStepIndex) {
                    ForEach(steps) { step in
                        VStack(spacing: 16) {
                            Spacer(minLength: 0)
                            Image(step.illustrationAssetName)
                                .renderingMode(.original)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity)
                                .frame(maxHeight: illustrationHeight)
                            Text(step.titleText)
                                .font(TextStyleTypographyScale.screenTitle())
                                .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .minimumScaleFactor(0.75)
                            Text(step.bodyText)
                                .font(TextStyleTypographyScale.bodyText())
                                .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 24)
                        .tag(step.identifier)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                HStack(spacing: 8) {
                    ForEach(steps) { step in
                        let isCurrent = step.identifier == currentStepIndex
                        ZStack {
                            if isCurrent {
                                Circle()
                                    .stroke(DisciplinePaletteColorTokens.softGlowLilac, lineWidth: 1.5)
                                    .frame(width: 16, height: 16)
                            }
                            Circle()
                                .fill(isCurrent ? DisciplinePaletteColorTokens.frostCreamText : DisciplinePaletteColorTokens.frostCreamText.opacity(0.35))
                                .frame(width: isCurrent ? 8 : 6, height: isCurrent ? 8 : 6)
                        }
                        .frame(width: 16, height: 16)
                    }
                }
                .padding(.bottom, 16)
                PrimaryActionCapsuleButton(
                    titleText: currentStepIndex == steps.count - 1 ? "Begin" : "Continue",
                    action: advance
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
                .accessibilityIdentifier("onboarding.continue")
            }
        }
        .disciplineScreenChrome()
    }

    private func advance() {
        let lastIndex = OnboardingJourneyStepCatalog.orderedSteps.count - 1
        if currentStepIndex >= lastIndex {
            onFinish()
        } else {
            withAnimation(.easeInOut(duration: 0.25)) {
                currentStepIndex += 1
            }
        }
    }
}
