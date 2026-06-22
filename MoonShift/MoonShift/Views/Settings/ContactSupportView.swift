import SwiftUI

struct ContactSupportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSubject: SupportSubject = .general
    @State private var customSubject: String = ""
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var message: String = ""
    @State private var isSubmitting = false
    @State private var submitResult: SubmitResult?

    enum SupportSubject: String, CaseIterable, Identifiable {
        case general = "General"
        case feature = "Feature Suggestion"
        case bug = "Bug Report"
        case question = "Usage Question"
        case performance = "Performance Issue"
        case ui = "UI Improvement"
        case other = "Other"

        var id: String { rawValue }
    }

    enum SubmitResult {
        case success
        case failure(String)
    }

    private let appName: String = "MoonShift"
    private let backendURL: String = "https://feedback-board.iocompile67692.workers.dev"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    subjectSection
                    if selectedSubject == .other {
                        customSubjectField
                    }
                    nameField
                    emailField
                    messageField
                    submitButton
                    if let result = submitResult {
                        resultView(result)
                    }
                }
                .padding()
            }
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("Contact Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.secondary)
                }
            }
        }
    }

    private var subjectSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Subject")
                .font(.caption)
                .foregroundStyle(Color.secondary)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(SupportSubject.allCases) { subject in
                    Button {
                        selectedSubject = subject
                    } label: {
                        Text(subject.rawValue)
                            .font(.caption)
                            .foregroundStyle(selectedSubject == subject ? Color.nightIndigo : Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(selectedSubject == subject ? Color.moonlightGold : Color.white.opacity(0.05))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(selectedSubject == subject ? Color.moonlightGold : Color.clear, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Subject: \(subject.rawValue)")
                }
            }
        }
    }

    private var customSubjectField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Custom Subject")
                .font(.caption)
                .foregroundStyle(Color.secondary)
            TextField("Specify your topic", text: $customSubject)
                .padding(12)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .foregroundStyle(Color.white)
        }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Name")
                .font(.caption)
                .foregroundStyle(Color.secondary)
            TextField("Your name", text: $name)
                .padding(12)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .foregroundStyle(Color.white)
                .accessibilityLabel("Your name")
        }
    }

    private var emailField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Email")
                .font(.caption)
                .foregroundStyle(Color.secondary)
            TextField("you@example.com", text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .padding(12)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .foregroundStyle(Color.white)
                .accessibilityLabel("Your email address")
        }
    }

    private var messageField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Message")
                .font(.caption)
                .foregroundStyle(Color.secondary)
            TextEditor(text: $message)
                .frame(minHeight: 120)
                .padding(8)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .foregroundStyle(Color.white)
                .accessibilityLabel("Your message")
        }
    }

    private var submitButton: some View {
        Button {
            Task { await submitFeedback() }
        } label: {
            HStack {
                if isSubmitting {
                    ProgressView()
                        .tint(Color.nightIndigo)
                }
                Text(isSubmitting ? "Sending..." : "Submit Feedback")
                    .font(.headline)
                    .foregroundStyle(Color.nightIndigo)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.moonlightGold)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .disabled(isSubmitting || !isFormValid)
        .accessibilityLabel("Submit feedback")
    }

    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        email.contains("@") &&
        !message.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func effectiveSubject() -> String {
        if selectedSubject == .other && !customSubject.trimmingCharacters(in: .whitespaces).isEmpty {
            return customSubject.trimmingCharacters(in: .whitespaces)
        }
        return selectedSubject.rawValue
    }

    private func submitFeedback() async {
        isSubmitting = true
        defer { isSubmitting = false }

        let requestBody: [String: Any] = [
            "name": name.trimmingCharacters(in: .whitespaces),
            "email": email.trimmingCharacters(in: .whitespaces),
            "subject": effectiveSubject(),
            "message": message.trimmingCharacters(in: .whitespaces),
            "app_name": appName
        ]

        guard let url = URL(string: "\(backendURL)/api/feedback"),
              let httpBody = try? JSONSerialization.data(withJSONObject: requestBody) else {
            submitResult = .failure("Could not prepare request.")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody

        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse,
               (200...299).contains(httpResponse.statusCode) {
                submitResult = .success
            } else {
                submitResult = .failure("Server returned an error. Please try again later.")
            }
        } catch {
            submitResult = .failure("Network error: \(error.localizedDescription)")
        }
    }

    @ViewBuilder
    private func resultView(_ result: SubmitResult) -> some View {
        switch result {
        case .success:
            VStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(Color.recoveryGood)
                Text("Feedback sent! We'll get back to you soon.")
                    .font(.subheadline)
                    .foregroundStyle(Color.recoveryGood)
                    .multilineTextAlignment(.center)
                Button("Done") { dismiss() }
                    .foregroundStyle(Color.moonlightGold)
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.recoveryGood.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        case .failure(let msg):
            VStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title)
                    .foregroundStyle(Color.recoveryMid)
                Text(msg)
                    .font(.subheadline)
                    .foregroundStyle(Color.recoveryMid)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.recoveryMid.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
