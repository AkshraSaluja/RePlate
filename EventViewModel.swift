import SwiftUI
import Combine

class EventViewModel: ObservableObject {
    @Published var isDark: Bool = true
    @Published var selectedTab: Int = 0
    @Published var plan: EventPlan = EventPlan()
    @Published var guestsText: String = ""
    @Published var platesText: String = ""
    @Published var priceText: String  = ""
    @Published var surplusInput: SurplusInput = SurplusInput()
    @Published var surplusAssessment: SurplusAssessment? = nil
    @Published var hasAssessed: Bool = false
    @Published var impactMetrics: ImpactMetrics = ImpactMetrics()
    var isPlanValid: Bool {
        plan.expectedGuests > 0 && plan.platesPrepared > 0 && plan.pricePerPlate > 0
    }

    
    func updatePlan() {
        let guests = Int(guestsText)   ?? 0
        let plates = Int(platesText)   ?? 0
        let price  = Double(priceText) ?? 0.0

        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            plan.expectedGuests = guests
            plan.platesPrepared = plates
            plan.pricePerPlate  = price
        }

        impactMetrics = ImpactCalculator.calculate(surplusPlates: plan.surplusPlates)
    }

    func assessSurplus() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
            surplusAssessment = FoodFateEngine.classify(input: surplusInput)
            hasAssessed = true
        }
    }

    func reset() {
        withAnimation {
            plan              = EventPlan()
            guestsText        = ""
            platesText        = ""
            priceText         = ""
            surplusInput      = SurplusInput()
            surplusAssessment = nil
            hasAssessed       = false
            impactMetrics     = ImpactMetrics()
        }
    }
}
