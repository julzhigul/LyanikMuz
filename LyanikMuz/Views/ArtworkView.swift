import SwiftUI

struct ArtworkView: View {
    let image: UIImage?
    var size: CGFloat = 48
    var cornerRadius: CGFloat = 10

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    LinearGradient(colors: [.lmLilacDeep, .lmLilac],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: "music.note")
                        .foregroundColor(.lmLemonSoft)
                        .font(.system(size: size * 0.4))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}
