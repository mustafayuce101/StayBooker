import SwiftUI
import UIKit

enum Theme {
    static let primary = Color(red: 0.0, green: 0.44, blue: 0.78)      // deep blue
    static let accent = Color(red: 1.0, green: 0.50, blue: 0.0)        // warm orange
    static let surface = Color(UIColor.secondarySystemGroupedBackground)
    static let background = Color(UIColor.systemGroupedBackground)
    static let ratingGreen = Color(red: 0.0, green: 0.53, blue: 0.24)
    static let textSecondary = Color.secondary
    static let divider = Color(UIColor.separator)

    static let cornerRadius: CGFloat = 14
    static let cardShadow = Color.black.opacity(0.08)
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.primary.opacity(configuration.isPressed ? 0.8 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.primary)
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .background(Theme.primary.opacity(configuration.isPressed ? 0.15 : 0.08))
            .clipShape(Capsule())
    }
}

extension Decimal {
    var currencyFormatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: self as NSDecimalNumber) ?? "€\(self)"
    }
}

extension Date {
    var shortFormatted: String {
        let f = DateFormatter()
        f.dateFormat = "E, MMM d"
        return f.string(from: self)
    }
}
