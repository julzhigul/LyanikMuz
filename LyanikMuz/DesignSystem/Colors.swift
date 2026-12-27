import SwiftUI

/// Единая палитра LyanikMuz: чёрный фон, сиреневые акценты, пастельно-лимонные хайлайты.
extension Color {
    static let lmBackground   = Color(red: 0.06, green: 0.06, blue: 0.08)   // почти чёрный
    static let lmSurface      = Color(red: 0.11, green: 0.10, blue: 0.14)   // карточки/строки
    static let lmSurfaceAlt   = Color(red: 0.15, green: 0.13, blue: 0.19)

    static let lmLilac        = Color(red: 0.62, green: 0.51, blue: 0.86)   // основной сиреневый
    static let lmLilacDeep    = Color(red: 0.44, green: 0.33, blue: 0.68)

    static let lmLemon        = Color(red: 0.96, green: 0.94, blue: 0.68)   // пастельный лимонный
    static let lmLemonSoft    = Color(red: 0.98, green: 0.97, blue: 0.85)

    static let lmTextPrimary   = Color.white.opacity(0.95)
    static let lmTextSecondary = Color.white.opacity(0.55)
}

/// Общие модификаторы для карточек в стиле приложения
struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.lmSurface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

extension View {
    func lmCard() -> some View { modifier(CardBackground()) }
}
