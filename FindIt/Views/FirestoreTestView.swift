
import SwiftUI
import FirebaseAuth

struct FirestoreTestView: View {

    @State private var title = "Black Wallet"
    @State private var description = "A black wallet lost near the university library."
    @State private var category = "Accessories"
    @State private var itemType = "lost"

    @State private var items: [FindItItem] = []
    @State private var message = "Ready to connect to Firestore."
    @State private var isLoading = false

    var body: some View {

        NavigationStack {

            Form {

                Section("Firebase Connection") {

                    Text(message)
                        .font(.subheadline)

                    Button("Save My User Profile") {
                        saveProfile()
                    }

                    Button("Load Items From Firestore") {
                        loadItems()
                    }
                }

                Section("Create Test Item") {

                    TextField("Item title", text: $title)

                    TextField(
                        "Description",
                        text: $description,
                        axis: .vertical
                    )
                    .lineLimit(3...5)

                    TextField("Category", text: $category)

                    Picker("Item Type", selection: $itemType) {
                        Text("Lost").tag("lost")
                        Text("Found").tag("found")
                    }

                    Button("Save Test Item") {
                        createItem()
                    }
                    .disabled(isLoading || title.isEmpty)
                }

                Section("Items From Firestore") {

                    if items.isEmpty {
                        Text("No items loaded yet.")
                            .foregroundColor(.secondary)
                    }

                    ForEach(items) { item in

                        VStack(alignment: .leading, spacing: 5) {

                            Text(item.title)
                                .font(.headline)

                            Text(item.description)
                                .font(.subheadline)

                            Text("\(item.category) • \(item.itemType.uppercased())")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 5)
                    }
                }

                Section {
                    Button("Log Out", role: .destructive) {
                        do {
                            try Auth.auth().signOut()
                        } catch {
                            message = error.localizedDescription
                        }
                    }
                }
            }
            .navigationTitle("FindIt Firestore Test")
            .overlay {
                if isLoading {
                    ProgressView()
                }
            }
            .onAppear {
                saveProfile()
            }
        }
    }

    // MARK: - Save User Profile

    private func saveProfile() {

        guard let user = Auth.auth().currentUser else {
            message = "No logged-in user found."
            return
        }

        isLoading = true

        FirestoreService.shared.saveUserProfile(
            uid: user.uid,
            fullName: user.displayName ?? "FindIt User",
            email: user.email ?? ""
        ) { result in

            isLoading = false

            switch result {
            case .success:
                message = "User profile saved successfully!"

            case .failure(let error):
                message = "Profile error: \(error.localizedDescription)"
            }
        }
    }

    // MARK: - Create Item

    private func createItem() {

        guard let user = Auth.auth().currentUser else {
            message = "Please log in first."
            return
        }

        isLoading = true

        FirestoreService.shared.createItem(
            title: title,
            description: description,
            category: category,
            itemType: itemType,
            ownerId: user.uid
        ) { result in

            isLoading = false

            switch result {
            case .success(let documentId):
                message = "Item saved! ID: \(documentId)"
                loadItems()

            case .failure(let error):
                message = "Item error: \(error.localizedDescription)"
            }
        }
    }

    // MARK: - Load Items

    private func loadItems() {

        isLoading = true

        FirestoreService.shared.fetchItems { result in

            isLoading = false

            switch result {
            case .success(let loadedItems):
                items = loadedItems
                message = "Loaded \(loadedItems.count) item(s)."

            case .failure(let error):
                message = "Loading error: \(error.localizedDescription)"
            }
        }
    }
}
