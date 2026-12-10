import SwiftUI

struct SignupView: View {
    @StateObject private var vm = SignupViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Your details") {
                    TextField("Name", text: $vm.name)
                    TextField("Age", text: $vm.age)
                        .keyboardType(.numberPad)
                    PinField(text: $vm.pin)
                        .frame(height: 36)
                }

                if let error = vm.visibleError {
                    Text(error).foregroundStyle(.red)
                }

                Button("Submit") {
                    print("Signed up: \(vm.name)")
                }
                .disabled(!vm.canSubmit)
            }
            .navigationTitle("Sign up")
        }
    }
}
