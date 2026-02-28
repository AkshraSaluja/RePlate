import Foundation
enum StorageType: String, CaseIterable, Identifiable {
    case refrigerated    = "Refrigerated"
    case roomTemperature = "Room Temp"
    case frozen          = "Frozen"
    case hot             = "Hot Holding"
    var id: String { rawValue }
}
enum FoodCategory: String, CaseIterable, Identifiable {
    case cooked  = "Cooked"
    case raw     = "Raw"
    case bakery  = "Bakery"
    case dairy   = "Dairy"
    case dessert = "Dessert"
    var id: String { rawValue }
}
enum FoodFate: String {
    case safeToDistribute = "Safe to Distribute"
    case controlledSharing = "Controlled Sharing"
    case repurpose = "Repurpose"
    case compost   = "Compost"
}
struct SurplusAssessment {
    var fate: FoodFate   = .safeToDistribute
    var recommendation: String = ""
    var actionLabel: String    = ""
    var emoji: String          = "✅"
    var accentHex: String      = "#16a34a"
}
struct EventPlan {
    var expectedGuests: Int    = 0
    var platesPrepared: Int    = 0
    var pricePerPlate: Double  = 0.0

    var totalRevenuePotential: Double { Double(platesPrepared) * pricePerPlate }
    var expectedConsumption: Int      { min(expectedGuests, platesPrepared) }
    var surplusPlates: Int            { max(platesPrepared - expectedGuests, 0) }
    var wasteCost: Double             { Double(surplusPlates) * pricePerPlate }

    var wastePercentage: Double {
        guard platesPrepared > 0 else { return 0 }
        return (Double(surplusPlates) / Double(platesPrepared)) * 100.0
    }

    var optimizedPlates: Int          { Int(ceil(Double(expectedGuests) * 1.05)) }
    var optimizedSurplus: Int         { max(optimizedPlates - expectedGuests, 0) }
    var optimizedWaste: Double        { Double(optimizedSurplus) * pricePerPlate }
    var optimizedSavings: Double      { wasteCost - optimizedWaste }

    var wasteReductionPercentage: Double {
        guard wasteCost > 0 else { return 0 }
        return ((wasteCost - optimizedWaste) / wasteCost) * 100.0
    }

    var platesReduced: Int { max(platesPrepared - optimizedPlates, 0) }
}
struct SurplusInput {
    var foodType: FoodCategory = .cooked
    var storageType: StorageType = .refrigerated
    var hoursSinceCooked: Double = 0.0
    var surplusPlates: Int       = 0
}
struct ImpactMetrics {
    var co2Kilograms: Double = 0
    var waterLiters: Double  = 0
    var mealsServed: Int     = 0
}
