import SwiftUI
import UIKit

/// UIKit text field wrapped for SwiftUI. Digits only, max 6.
/// iOS lets us reject bad input BEFORE it appears (shouldChangeCharactersIn).
struct PinField: UIViewRepresentable {
    @Binding var text: String

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.placeholder = "PIN"
        field.isSecureTextEntry = true
        field.keyboardType = .numberPad
        field.borderStyle = .roundedRect
        field.delegate = context.coordinator
        return field
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        context.coordinator.parent = self            // keep the binding fresh
        if uiView.text != text { uiView.text = text }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: PinField
        init(_ parent: PinField) { self.parent = parent }

        func textField(_ textField: UITextField,
                       shouldChangeCharactersIn range: NSRange,
                       replacementString string: String) -> Bool {
            let current = textField.text ?? ""
            guard let swiftRange = Range(range, in: current) else { return false }
            let updated = current.replacingCharacters(in: swiftRange, with: string)

            guard updated.count <= 6,
                  updated.allSatisfy({ ("0"..."9").contains($0) }) else { return false }

            parent.text = updated
            return true
        }
    }
}
