import SwiftUI

/// Заглушка-пояснение на месте «Перенести из…».
/// Мы намеренно не делаем интеграцию с Яндекс.Музыкой/VK Музыкой в обход их API —
/// у них нет публичного способа выгрузить чужую медиатеку, и это нарушало бы
/// условия использования этих сервисов и права правообладателей.
/// Официальная и легальная альтернатива — MusicKit от Apple.
struct AppleMusicInfoView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Поиск через Apple Music")
                        .font(.title2.weight(.semibold))
                        .foregroundColor(.lmTextPrimary)

                    Text("Чтобы дать пользователям официальный поиск и прослушивание миллионов треков без нарушения авторских прав, в LyanikMuz можно подключить MusicKit — официальный фреймворк Apple.")
                        .foregroundColor(.lmTextSecondary)

                    Text("Для этого потребуется:")
                        .foregroundColor(.lmTextPrimary)
                        .font(.subheadline.weight(.semibold))

                    VStack(alignment: .leading, spacing: 8) {
                        bullet("Аккаунт Apple Developer Program")
                        bullet("MusicKit identifier и ключ, выпущенные в Apple Developer Portal")
                        bullet("Разрешение пользователя на доступ к Apple Music (запрос через MusicAuthorization)")
                        bullet("У слушателя должна быть активная подписка Apple Music для полного воспроизведения")
                    }

                    Text("Это заменяет пункт «Перенести из Яндекс.Музыки / VK Музыки» из исходного ТЗ: у этих сервисов нет официального способа выгрузить чужую медиатеку в стороннее приложение, поэтому такая функция была бы нелегальной. MusicKit — законный путь к похожему результату.")
                        .foregroundColor(.lmTextSecondary)
                        .padding(.top, 8)
                }
                .padding(20)
            }
            .background(Color.lmBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                        .foregroundColor(.lmLemon)
                }
            }
        }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle().fill(Color.lmLilac).frame(width: 6, height: 6).padding(.top, 6)
            Text(text).foregroundColor(.lmTextSecondary)
        }
    }
}
