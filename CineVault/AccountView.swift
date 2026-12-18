import SwiftUI

struct AccountView: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var library: Library
    @State private var showPass = false

    private var passText: String {
        let a = library.access
        if !a.needsPass { return "Free (no pass needed)" }
        if a.active { return a.ends.isEmpty ? "Active" : "Active until " + prettyDate(a.ends) }
        return "No active pass"
    }

    private func prettyDate(_ iso: String) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        guard let d = f.date(from: iso) else { return iso }
        let out = DateFormatter()
        out.dateStyle = .medium
        out.timeStyle = .short
        return out.string(from: d)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    row("Name", session.name)
                    row("User name", session.username)
                    row("Pass", passText)
                    if library.access.needsPass {
                        Button("Get a pass") { showPass = true }
                    }
                }
                .listRowBackground(Theme.card)

                Section(header: Text("PC")) {
                    row("Address", session.baseURL)
                    Button("Refresh movie list") {
                        Task { await library.load(session) }
                    }
                }
                .listRowBackground(Theme.card)

                Section {
                    Button("Sign out", role: .destructive) {
                        session.signOut()
                    }
                }
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("Account")
            .sheet(isPresented: $showPass) {
                PassView()
            }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundColor(.white)
            Spacer()
            Text(value)
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.trailing)
        }
    }
}
