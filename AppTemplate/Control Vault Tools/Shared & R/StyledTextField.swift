import SwiftUI

struct StyledTextField: View {
    @Binding var text: String
    var placeholder: String
    var cornerRadius: CGFloat = 12.fitH
    var horizontalPadding: CGFloat = 12.fitW
    var verticalPadding: CGFloat = 10.fitH
    var placeholderColor: Color = Color(white: 0.7)
    var textColor: Color = .white
    var backgroundColor: Color = .black

    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(backgroundColor)

            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(placeholderColor)
                    .padding(.horizontal, horizontalPadding)
                    .padding(.vertical, verticalPadding)
                    .allowsHitTesting(false)
            }

            TextField("", text: $text)
                .foregroundColor(textColor)
                .submitLabel(.done)
                .padding(.horizontal, horizontalPadding)
                .padding(.vertical, verticalPadding)
                .accessibilityLabel(placeholder)
        }
        .cornerRadius(cornerRadius)
        .frame(height: 40.fitH)
        .keyboardDismissToolbar()
    }
}
