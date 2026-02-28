import Foundation
struct FoodFateEngine {
    static func classify(input: SurplusInput) -> SurplusAssessment {
        var a = SurplusAssessment()
        if isUnsafe(food: input.foodType, storage: input.storageType, hours: input.hoursSinceCooked) {
            a.fate          = .compost
            a.emoji         = "♻️"
            a.actionLabel   = "Plan Composting"
            a.accentHex     = "#a16207"
            a.recommendation = "This food has exceeded safe holding time. Composting prevents contamination and returns nutrients to the soil. Do not distribute."
            return a
        }
        if input.surplusPlates > 50 {
            a.fate          = .safeToDistribute
            a.emoji         = "🏢"
            a.actionLabel   = "Contact Food Bank"
            a.accentHex     = "#16a34a"
            a.recommendation = "\(input.surplusPlates) plates — ideal for bulk donation to a shelter or community kitchen. Reach out today."
            return a
        }
        if input.surplusPlates < 10 {
            a.fate          = .safeToDistribute
            a.emoji         = "🏘️"
            a.actionLabel   = "Share Locally"
            a.accentHex     = "#0d9488"
            a.recommendation = "\(input.surplusPlates) plates — perfect for neighbors, staff, or a nearby community group."
            return a
        }
        switch input.foodType {
        case .cooked:
            a.fate = .controlledSharing; a.emoji = "🤝"; a.actionLabel = "Distribute Now"
            a.accentHex = "#d97706"
            a.recommendation = "Distribute within 2 hours in sealed containers with time labels."
        case .raw:
            a.fate = .repurpose; a.emoji = "🥗"; a.actionLabel = "Transform It"
            a.accentHex = "#2563eb"
            a.recommendation = "Repurpose into soups, stir-fries, or wraps with proper cooking."
        case .bakery:
            a.fate = .controlledSharing; a.emoji = "🥖"; a.actionLabel = "Package & Donate"
            a.accentHex = "#7c3aed"
            a.recommendation = "Bag, label, and distribute to staff or a local pantry today."
        case .dairy:
            a.fate = .controlledSharing; a.emoji = "🧀"; a.actionLabel = "Keep Cold & Share"
            a.accentHex = "#0891b2"
            a.recommendation = "Keep refrigerated. Distribute to known individuals before day's end."
        case .dessert:
            a.fate = .controlledSharing; a.emoji = "🍰"; a.actionLabel = "Box & Offer"
            a.accentHex = "#db2777"
            a.recommendation = "Box and offer to guests, staff, or neighbors — best shared same day."
        }

        return a
    }

    private static func isUnsafe(food: FoodCategory, storage: StorageType, hours: Double) -> Bool {
        switch storage {
        case .refrigerated:
            switch food {
            case .raw: return hours > 24; case .cooked: return hours > 72
            case .bakery: return hours > 48; case .dairy: return hours > 48; case .dessert: return hours > 48
            }
        case .roomTemperature:
            switch food {
            case .raw: return hours > 2; case .cooked: return hours > 4
            case .bakery: return hours > 12; case .dairy: return hours > 2; case .dessert: return hours > 4
            }
        case .frozen:
            return hours > 720
        case .hot:
            return hours > 4
        }
    }
}
