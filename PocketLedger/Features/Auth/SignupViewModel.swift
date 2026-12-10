import Foundation
import Combine

enum SignupError: String {
    case nameRequired = "Name is required"
    case ageNotNumber = "Age must be a number"
    case tooYoung     = "Age must be 18 or more"
    case badPin       = "PIN must be 6 digits"
}

final class SignupViewModel: ObservableObject {
    @Published var name = ""
    @Published var age = ""
    @Published var pin = ""

    @Published private(set) var validation: SignupError? = .nameRequired

    var canSubmit: Bool { validation == nil }

    /// Hide the error until the user has typed something.
    var visibleError: String? {
        let untouched = name.isEmpty && age.isEmpty && pin.isEmpty
        return untouched ? nil : validation?.rawValue
    }

    init() {
        Publishers.CombineLatest3($name, $age, $pin)
            .map { Self.validate(name: $0, age: $1, pin: $2) }
            .removeDuplicates()
            .assign(to: &$validation)
    }

    /// One rule, one place. Pure function: easy to unit test (Day 12).
    static func validate(name: String, age: String, pin: String) -> SignupError? {
        if name.isEmpty { return .nameRequired }
        guard let years = Int(age) else { return .ageNotNumber }
        if years < 18 { return .tooYoung }
        if pin.count != 6 || !pin.allSatisfy({ ("0"..."9").contains($0) }) { return .badPin }
        return nil
    }
}
