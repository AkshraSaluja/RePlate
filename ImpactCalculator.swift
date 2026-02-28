import Foundation
struct ImpactCalculator {
    static let co2PerPlate:   Double = 1.25    // kg CO2
    static let waterPerPlate: Double = 200.0   // liters
    static func calculate(surplusPlates: Int) -> ImpactMetrics {
        let p = Double(surplusPlates)
        return ImpactMetrics(
            co2Kilograms: p * co2PerPlate,
            waterLiters:  p * waterPerPlate,
            mealsServed:  surplusPlates
        )
    }
}
