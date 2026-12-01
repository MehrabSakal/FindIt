import SwiftUI
import FirebaseAuth
import FirebaseFirestore

// MARK: - MODELS

struct FindItPost: Identifiable {
    let id: String
    let title: String
    let description: String
    let category: String
    let itemType: String
    let ownerId: String
    let location: String
    let createdAt: Date

    init?(document: QueryDocumentSnapshot) {
        let d = document.data()

        guard
            let title = d["title"] as? String,
            let description = d["description"] as? String,
            let category = d["category"] as? String,
            let itemType = d["itemType"] as? String,
            let ownerId = d["ownerId"] as? String
        else { return nil }

        id = document.documentID
        self.title = title
        self.description = description
        self.category = category
        self.itemType = itemType
        self.ownerId = ownerId
        location = d["location"] as? String ?? ""
        createdAt = (d["createdAt"] as? Timestamp)?.dateValue() ?? Date()
    }
}

struct FindItClaim: Identifiable {
    let id: String
    let itemId: String
    let itemTitle: String
    let claimantId: String
    let claimantEmail: String
    let ownerId: String
    let details: String
    let status: String

    init?(document: QueryDocumentSnapshot) {
        let d = document.data()

        guard
            let itemId = d["itemId"] as? String,
            let itemTitle = d["itemTitle"] as? String,
            let claimantId = d["claimantId"] as? String,
            let ownerId = d["ownerId"] as? String,
            let details = d["details"] as? String,
            let status = d["status"] as? String
        else { return nil }

        id = document.documentID
        self.itemId = itemId
        self.itemTitle = itemTitle
        self.claimantId = claimantId
        claimantEmail = d["claimantEmail"] as? String ?? ""
        self.ownerId = ownerId
        self.details = details
        self.status = status
    }
}

struct ChatRoom: Identifiable {
    let id: String
    let itemId: String
    let itemTitle: String
    let ownerId: String
    let senderId: String
    let senderEmail: String
}

// MARK: - HOME

struct HomeView: View {
    var body: some View {
        TabView {
            ExploreView()
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Explore")
                }

            CreatePostView()
                .tabItem {
                    Image(systemName: "plus.circle.fill")
                    Text("Post")
                }

            ClaimsView()
                .tabItem {
                    Image(systemName: "checkmark.seal")
                    Text("Claims")
                }

            MyPostsView()
                .tabItem {
                    Image(systemName: "square.grid.2x2")
                    Text("My Posts")
                }

            ProfileView()
                .tabItem {
                    Image(systemName: "person.crop.circle")
                    Text("Profile")
                }
        }
        .tint(Color.teal)
    }
}

// MARK: - EXPLORE

struct ExploreView: View {
    @State private var posts: [FindItPost] = []
    @State private var searchText = ""
    @State private var filter = "All"
    @State private var selectedPost: FindItPost?
    @State private var errorMessage = ""
    @State private var showError = false

    private let db = Firestore.firestore()

    private var filteredPosts: [FindItPost] {
        posts.filter { post in
            let typeMatch = filter == "All" || post.itemType == filter
            let searchMatch = searchText.isEmpty ||
                post.title.localizedCaseInsensitiveContains(searchText) ||
                post.description.localizedCaseInsensitiveContains(searchText) ||
                post.location.localizedCaseInsensitiveContains(searchText)

            return typeMatch && searchMatch
        }
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("FindIt")
                    .font(.largeTitle.bold())

                Text("Find what you lost. Return what you found.")
                    .foregroundColor(.secondary)

                TextField("Search items...", text: $searchText)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)

                HStack {
                    ForEach(["All", "Lost", "Found"], id: \.self) { value in
                        Button(value) {
                            filter = value
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(filter == value ? Color.teal : Color(.systemGray5))
                        .foregroundColor(filter == value ? .white : .primary)
                        .cornerRadius(20)
                    }

                    Spacer()

                    Button {
                        loadPosts()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }

                if filteredPosts.isEmpty {
                    Spacer()
                    Text("No posts found.")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredPosts) { post in
                                Button {
                                    selectedPost = post
                                } label: {
                                    PostCard(post: post)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding()
            .navigationBarHidden(true)
            .onAppear {
                loadPosts()
            }
            .sheet(item: $selectedPost) { post in
                PostDetailView(post: post) {
                    loadPosts()
                }
            }
            .alert("FindIt", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func loadPosts() {
        guard Auth.auth().currentUser != nil else { return }

        db.collection("items")
            .order(by: "createdAt", descending: true)
            .limit(to: 100)
            .getDocuments { snapshot, error in
                if let error = error {
                    errorMessage = error.localizedDescription
                    showError = true
                    return
                }

                posts = snapshot?.documents.compactMap {
                    FindItPost(document: $0)
                } ?? []
            }
    }
}

// MARK: - POST CARD

struct PostCard: View {
    let post: FindItPost

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "cube.box.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.teal)

                Spacer()

                Text(post.itemType.uppercased())
                    .font(.caption.bold())
                    .foregroundColor(post.itemType == "Lost" ? .red : .green)
            }

            Text(post.title)
                .font(.headline)
                .foregroundColor(.primary)

            Text(post.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)

            HStack {
                Label(post.category, systemImage: "tag")
                Spacer()
                Label(post.location, systemImage: "location")
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)
    }
}

// MARK: - CREATE POST

struct CreatePostView: View {
    @State private var title = ""
    @State private var description = ""
    @State private var category = "Electronics"
    @State private var location = ""
    @State private var itemType = "Lost"
    @State private var saving = false
    @State private var message = ""
    @State private var showAlert = false

    private let db = Firestore.firestore()

    private let categories = [
        "Electronics", "Accessories", "Books",
        "Clothing", "Documents", "Other"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Information") {
                    TextField("Item name", text: $title)

                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...5)

                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) {
                            Text($0)
                        }
                    }

                    TextField("Location", text: $location)
                }

                Section("Post Type") {
                    Picker("Type", selection: $itemType) {
                        Text("Lost").tag("Lost")
                        Text("Found").tag("Found")
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Button {
                        createPost()
                    } label: {
                        HStack {
                            Spacer()
                            if saving {
                                ProgressView()
                            } else {
                                Text("Publish Post").bold()
                            }
                            Spacer()
                        }
                    }
                    .disabled(
                        saving ||
                        title.trimmingCharacters(in: .whitespaces).isEmpty ||
                        description.trimmingCharacters(in: .whitespaces).isEmpty ||
                        location.trimmingCharacters(in: .whitespaces).isEmpty
                    )
                }
            }
            .navigationTitle("Post an Item")
            .alert("FindIt", isPresented: $showAlert) {
                Button("OK") { }
            } message: {
                Text(message)
            }
        }
    }

    private func createPost() {
        guard let user = Auth.auth().currentUser else {
            message = "Please log in first."
            showAlert = true
            return
        }

        saving = true

        let data: [String: Any] = [
            "title": title.trimmingCharacters(in: .whitespaces),
            "description": description.trimmingCharacters(in: .whitespaces),
            "category": category,
            "itemType": itemType,
            "ownerId": user.uid,
            "location": location.trimmingCharacters(in: .whitespaces),
            "createdAt": FieldValue.serverTimestamp()
        ]

        db.collection("items").addDocument(data: data) { error in
            saving = false

            if let error = error {
                message = error.localizedDescription
            } else {
                title = ""
                description = ""
                location = ""
                category = "Electronics"
                itemType = "Lost"
                message = "Your post has been published!"
            }

            showAlert = true
        }
    }
}

// MARK: - POST DETAILS

struct PostDetailView: View {
    let post: FindItPost
    var onChange: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showEdit = false
    @State private var showDeleteAlert = false
    @State private var showClaim = false
    @State private var showInbox = false
    @State private var activeChat: ChatRoom?
    @State private var errorMessage = ""
    @State private var showError = false
    @State private var openingChat = false

    private let db = Firestore.firestore()

    private var isOwner: Bool {
        Auth.auth().currentUser?.uid == post.ownerId
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 17) {
                Image(systemName: "cube.box.fill")
                    .font(.system(size: 75))
                    .foregroundColor(.teal)
                    .frame(maxWidth: .infinity)
                    .padding()

                Text(post.title)
                    .font(.largeTitle.bold())

                Text(post.description)

                Label(post.category, systemImage: "tag")
                Label(post.location, systemImage: "location")
                Label(post.itemType, systemImage: "info.circle")

                Spacer()

                if isOwner {
                    Button {
                        showInbox = true
                    } label: {
                        Label("View Messages", systemImage: "message.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.teal)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }

                    Button {
                        showEdit = true
                    } label: {
                        Label("Edit My Post", systemImage: "pencil")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }

                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("Delete My Post", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                            .padding()
                    }

                } else {
                    Button {
                        openChat()
                    } label: {
                        HStack {
                            if openingChat {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Label("Message Poster", systemImage: "message.fill")
                            }
                        }
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.teal)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(openingChat)

                    if post.itemType == "Found" {
                        Button {
                            showClaim = true
                        } label: {
                            Label("Claim This Item", systemImage: "checkmark.seal")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                }

                Button("Close") {
                    dismiss()
                }
                .frame(maxWidth: .infinity)
            }
            .padding()
            .navigationTitle("Item Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showEdit) {
                EditPostView(post: post) {
                    onChange()
                    dismiss()
                }
            }
            .sheet(isPresented: $showClaim) {
                SubmitClaimView(post: post)
            }
            .sheet(isPresented: $showInbox) {
                PostInboxView(post: post)
            }
            .sheet(item: $activeChat) { room in
                ChatRoomView(room: room)
            }
            .alert("Delete Post?", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) { }

                Button("Delete", role: .destructive) {
                    deletePost()
                }
            } message: {
                Text("This post will be permanently deleted.")
            }
            .alert("FindIt", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func openChat() {
        guard let user = Auth.auth().currentUser else { return }

        openingChat = true

        let chatId = user.uid
        let chatRef = db.collection("items")
            .document(post.id)
            .collection("chats")
            .document(chatId)

        // Create the chat if it does not exist, or refresh its metadata if it does.
        // This avoids reading a not-yet-created chat document, which can be denied
        // by Firestore rules before the first message has been sent.
        let data: [String: Any] = [
            "itemId": post.id,
            "itemTitle": post.title,
            "ownerId": post.ownerId,
            "senderId": user.uid,
            "senderEmail": user.email ?? "",
            "participants": [post.ownerId, user.uid],
            "updatedAt": FieldValue.serverTimestamp()
        ]

        let room = ChatRoom(
            id: chatId,
            itemId: post.id,
            itemTitle: post.title,
            ownerId: post.ownerId,
            senderId: user.uid,
            senderEmail: user.email ?? ""
        )

        chatRef.setData(data, merge: true) { error in
            openingChat = false

            if let error = error {
                errorMessage = error.localizedDescription
                showError = true
            } else {
                activeChat = room
            }
        }
    }

    private func deletePost() {
        guard isOwner else { return }

        db.collection("items").document(post.id).delete { error in
            if let error = error {
                errorMessage = error.localizedDescription
                showError = true
            } else {
                onChange()
                dismiss()
            }
        }
    }
}

// MARK: - EDIT POST

struct EditPostView: View {
    let post: FindItPost
    var onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var description: String
    @State private var category: String
    @State private var location: String
    @State private var itemType: String
    @State private var saving = false
    @State private var errorMessage = ""
    @State private var showError = false

    private let db = Firestore.firestore()

    init(post: FindItPost, onSaved: @escaping () -> Void) {
        self.post = post
        self.onSaved = onSaved
        _title = State(initialValue: post.title)
        _description = State(initialValue: post.description)
        _category = State(initialValue: post.category)
        _location = State(initialValue: post.location)
        _itemType = State(initialValue: post.itemType)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Edit Information") {
                    TextField("Title", text: $title)

                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...5)

                    TextField("Category", text: $category)
                    TextField("Location", text: $location)

                    Picker("Type", selection: $itemType) {
                        Text("Lost").tag("Lost")
                        Text("Found").tag("Found")
                    }
                    .pickerStyle(.segmented)
                }

                Button {
                    saveChanges()
                } label: {
                    HStack {
                        Spacer()
                        if saving {
                            ProgressView()
                        } else {
                            Text("Save Changes").bold()
                        }
                        Spacer()
                    }
                }
                .disabled(saving || title.isEmpty || description.isEmpty || location.isEmpty)
            }
            .navigationTitle("Edit Post")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("FindIt", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func saveChanges() {
        guard Auth.auth().currentUser?.uid == post.ownerId else {
            errorMessage = "You cannot edit another user's post."
            showError = true
            return
        }

        saving = true

        db.collection("items").document(post.id).updateData([
            "title": title,
            "description": description,
            "category": category,
            "location": location,
            "itemType": itemType
        ]) { error in
            saving = false

            if let error = error {
                errorMessage = error.localizedDescription
                showError = true
            } else {
                onSaved()
            }
        }
    }
}

// MARK: - CLAIM SUBMISSION

struct SubmitClaimView: View {
    let post: FindItPost

    @Environment(\.dismiss) private var dismiss
    @State private var details = ""
    @State private var saving = false
    @State private var message = ""
    @State private var showAlert = false

    private let db = Firestore.firestore()

    var body: some View {
        NavigationStack {
            Form {
                Section("Claim: \(post.title)") {
                    Text("Explain why this item belongs to you. Include identifying details.")

                    TextField("Ownership details", text: $details, axis: .vertical)
                        .lineLimit(5...8)
                }

                Button {
                    submitClaim()
                } label: {
                    HStack {
                        Spacer()
                        if saving {
                            ProgressView()
                        } else {
                            Text("Submit Claim").bold()
                        }
                        Spacer()
                    }
                }
                .disabled(saving || details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .navigationTitle("Claim Item")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("FindIt", isPresented: $showAlert) {
                Button("OK") {
                    if message.contains("submitted") {
                        dismiss()
                    }
                }
            } message: {
                Text(message)
            }
        }
    }

    private func submitClaim() {
        guard let user = Auth.auth().currentUser else {
            message = "Please log in first."
            showAlert = true
            return
        }

        guard user.uid != post.ownerId else {
            message = "You cannot claim your own post."
            showAlert = true
            return
        }

        saving = true

        let data: [String: Any] = [
            "itemId": post.id,
            "itemTitle": post.title,
            "claimantId": user.uid,
            "claimantEmail": user.email ?? "",
            "ownerId": post.ownerId,
            "details": details,
            "status": "Pending",
            "createdAt": FieldValue.serverTimestamp()
        ]

        db.collection("claims").addDocument(data: data) { error in
            saving = false
            message = error?.localizedDescription ?? "Your claim has been submitted."
            showAlert = true
        }
    }
}

// MARK: - CLAIMS SCREEN

struct ClaimsView: View {
    @State private var claims: [FindItClaim] = []
    @State private var loading = false
    @State private var errorMessage = ""
    @State private var showError = false

    private let db = Firestore.firestore()

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    ProgressView("Loading claims...")
                } else if claims.isEmpty {
                    Text("No claims yet.")
                        .foregroundColor(.secondary)
                } else {
                    List {
                        ForEach(claims) { claim in
                            ClaimCard(claim: claim) {
                                loadClaims()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Claims")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        loadClaims()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .onAppear {
                loadClaims()
            }
            .alert("FindIt", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func loadClaims() {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        loading = true

        let group = DispatchGroup()
        var received: [FindItClaim] = []
        var submitted: [FindItClaim] = []
        var firstError: Error?

        group.enter()
        db.collection("claims")
            .whereField("ownerId", isEqualTo: uid)
            .getDocuments { snapshot, error in
                if let error = error {
                    firstError = error
                } else {
                    received = snapshot?.documents.compactMap {
                        FindItClaim(document: $0)
                    } ?? []
                }
                group.leave()
            }

        group.enter()
        db.collection("claims")
            .whereField("claimantId", isEqualTo: uid)
            .getDocuments { snapshot, error in
                if let error = error {
                    if firstError == nil { firstError = error }
                } else {
                    submitted = snapshot?.documents.compactMap {
                        FindItClaim(document: $0)
                    } ?? []
                }
                group.leave()
            }

        group.notify(queue: .main) {
            loading = false

            if let error = firstError {
                errorMessage = error.localizedDescription
                showError = true
                return
            }

            var combined = received + submitted
            var seen = Set<String>()
            combined = combined.filter { seen.insert($0.id).inserted }
            claims = combined
        }
    }
}

// MARK: - CLAIM CARD

struct ClaimCard: View {
    let claim: FindItClaim
    var onChange: () -> Void

    @State private var errorMessage = ""
    @State private var showError = false
    @State private var processing = false

    private let db = Firestore.firestore()

    private var isPostOwner: Bool {
        Auth.auth().currentUser?.uid == claim.ownerId
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(claim.itemTitle)
                .font(.headline)

            Text("Claim by: \(claim.claimantEmail)")
                .font(.subheadline)

            Text(claim.details)

            HStack {
                Text("Status: \(claim.status)")
                    .fontWeight(.semibold)
                    .foregroundColor(
                        claim.status == "Approved" ? .green :
                        claim.status == "Rejected" ? .red : .orange
                    )

                Spacer()

                if isPostOwner && claim.status == "Pending" {
                    Button("Approve") {
                        updateStatus("Approved")
                    }
                    .tint(.green)
                    .disabled(processing)

                    Button("Reject") {
                        updateStatus("Rejected")
                    }
                    .tint(.red)
                    .disabled(processing)
                }
            }
        }
        .padding(.vertical, 8)
        .alert("FindIt", isPresented: $showError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }

    private func updateStatus(_ status: String) {
        guard isPostOwner else { return }

        processing = true

        db.collection("claims").document(claim.id).updateData([
            "status": status,
            "updatedAt": FieldValue.serverTimestamp()
        ]) { error in
            processing = false

            if let error = error {
                errorMessage = error.localizedDescription
                showError = true
            } else {
                onChange()
            }
        }
    }
}

// MARK: - MY POSTS

struct MyPostsView: View {
    @State private var posts: [FindItPost] = []
    @State private var selectedPost: FindItPost?
    @State private var errorMessage = ""
    @State private var showError = false

    private let db = Firestore.firestore()

    var body: some View {
        NavigationStack {
            Group {
                if posts.isEmpty {
                    Text("You haven't posted anything yet.")
                        .foregroundColor(.secondary)
                } else {
                    List {
                        ForEach(posts) { post in
                            Button {
                                selectedPost = post
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(post.title)
                                        .font(.headline)
                                        .foregroundColor(.primary)

                                    Text("\(post.itemType) • \(post.location)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 5)
                            }
                        }
                    }
                }
            }
            .navigationTitle("My Posts")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        loadMyPosts()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .onAppear {
                loadMyPosts()
            }
            .sheet(item: $selectedPost) { post in
                PostDetailView(post: post) {
                    loadMyPosts()
                }
            }
            .alert("FindIt", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func loadMyPosts() {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("items")
            .whereField("ownerId", isEqualTo: uid)
            .getDocuments { snapshot, error in
                if let error = error {
                    errorMessage = error.localizedDescription
                    showError = true
                    return
                }

                posts = (snapshot?.documents.compactMap {
                    FindItPost(document: $0)
                } ?? []).sorted {
                    $0.createdAt > $1.createdAt
                }
            }
    }
}

// MARK: - POST OWNER INBOX

struct PostInboxView: View {
    let post: FindItPost

    @Environment(\.dismiss) private var dismiss
    @State private var rooms: [ChatRoom] = []
    @State private var selectedRoom: ChatRoom?
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showError = false

    private let db = Firestore.firestore()

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Loading conversations...")
                } else if rooms.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "message")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("No conversations yet.")
                            .font(.headline)
                        Text("When someone messages you about this post, the conversation will appear here.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(rooms) { room in
                            Button {
                                selectedRoom = room
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(room.senderEmail.isEmpty ? "FindIt User" : room.senderEmail)
                                        .font(.headline)
                                        .foregroundColor(.primary)

                                    Text("Conversation about \(room.itemTitle)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 5)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Post Messages")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        loadRooms()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .onAppear {
                loadRooms()
            }
            .sheet(item: $selectedRoom) { room in
                ChatRoomView(room: room)
            }
            .alert("FindIt", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func loadRooms() {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        isLoading = true

        // The query matches the Firestore rule: only the owner of this post
        // can list conversations where ownerId equals their authenticated UID.
        db.collection("items")
            .document(post.id)
            .collection("chats")
            .whereField("ownerId", isEqualTo: uid)
            .getDocuments { snapshot, error in

                isLoading = false

                if let error = error {
                    errorMessage = "Could not load conversations: \\(error.localizedDescription)"
                    showError = true
                    return
                }

                rooms = (snapshot?.documents ?? []).compactMap { document in
                    let d = document.data()

                    guard
                        let ownerId = d["ownerId"] as? String,
                        let senderId = d["senderId"] as? String,
                        ownerId == uid
                    else { return nil }

                    return ChatRoom(
                        id: document.documentID,
                        itemId: post.id,
                        itemTitle: d["itemTitle"] as? String ?? post.title,
                        ownerId: ownerId,
                        senderId: senderId,
                        senderEmail: d["senderEmail"] as? String ?? ""
                    )
                }
            }
    }
}

// MARK: - CHAT ROOM

struct ChatRoomView: View {
    let room: ChatRoom

    @Environment(\.dismiss) private var dismiss
    @State private var messages: [FindItMessage] = []
    @State private var messageText = ""
    @State private var sending = false
    @State private var errorMessage = ""
    @State private var showError = false
    @State private var listener: ListenerRegistration?

    private let db = Firestore.firestore()

    private var currentUserId: String {
        Auth.auth().currentUser?.uid ?? ""
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("Conversation about: \(room.itemTitle)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()

                Divider()

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { message in
                                messageBubble(message)
                                    .id(message.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _ in
                        if let last = messages.last {
                            withAnimation {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                }

                Divider()

                HStack(spacing: 10) {
                    TextField("Write a message...", text: $messageText)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(20)

                    Button {
                        sendMessage()
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .font(.title2)
                            .foregroundColor(.teal)
                    }
                    .disabled(
                        sending ||
                        messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    )
                }
                .padding()
            }
            .navigationTitle("Messages")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                listenForMessages()
            }
            .onDisappear {
                listener?.remove()
                listener = nil
            }
            .alert("Message", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func messageBubble(_ message: FindItMessage) -> some View {
        let isMine = message.senderId == currentUserId

        return HStack {
            if isMine {
                Spacer(minLength: 45)
            }

            VStack(alignment: .leading, spacing: 5) {
                if !isMine {
                    Text(message.senderEmail)
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                }

                Text(message.text)
                    .foregroundColor(isMine ? .white : .primary)

                Text(message.createdAt, style: .time)
                    .font(.caption2)
                    .foregroundColor(isMine ? .white.opacity(0.8) : .secondary)
            }
            .padding(12)
            .background(isMine ? Color.teal : Color(.systemGray5))
            .cornerRadius(15)

            if !isMine {
                Spacer(minLength: 45)
            }
        }
    }

    private func listenForMessages() {
        guard !currentUserId.isEmpty else { return }

        let messagesRef = db.collection("items")
            .document(room.itemId)
            .collection("chats")
            .document(room.id)
            .collection("messages")

        listener?.remove()

        listener = messagesRef
            .order(by: "createdAt")
            .addSnapshotListener { snapshot, error in

                if let error = error {
                    errorMessage = error.localizedDescription
                    showError = true
                    return
                }

                messages = snapshot?.documents.compactMap {
                    FindItMessage(document: $0)
                } ?? []
            }
    }

    private func sendMessage() {
        guard let user = Auth.auth().currentUser else {
            errorMessage = "Please log in first."
            showError = true
            return
        }

        let text = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        sending = true

        let messageData: [String: Any] = [
            "senderId": user.uid,
            "senderEmail": user.email ?? "",
            "text": text,
            "createdAt": FieldValue.serverTimestamp()
        ]

        let chatRef = db.collection("items")
            .document(room.itemId)
            .collection("chats")
            .document(room.id)

        chatRef.collection("messages")
            .addDocument(data: messageData) { error in

                if let error = error {
                    sending = false
                    errorMessage = error.localizedDescription
                    showError = true
                    return
                }

                chatRef.updateData([
                    "updatedAt": FieldValue.serverTimestamp()
                ]) { updateError in
                    sending = false

                    if let updateError = updateError {
                        errorMessage = updateError.localizedDescription
                        showError = true
                    } else {
                        messageText = ""
                    }
                }
            }
    }
}

// MARK: - MESSAGE MODEL

struct FindItMessage: Identifiable {
    let id: String
    let senderId: String
    let senderEmail: String
    let text: String
    let createdAt: Date

    init?(document: QueryDocumentSnapshot) {
        let d = document.data()

        guard
            let senderId = d["senderId"] as? String,
            let text = d["text"] as? String
        else { return nil }

        id = document.documentID
        self.senderId = senderId
        senderEmail = d["senderEmail"] as? String ?? ""
        self.text = text
        createdAt = (d["createdAt"] as? Timestamp)?.dateValue() ?? Date()
    }
}

// MARK: - PROFILE

struct ProfileView: View {
    @State private var showLogoutAlert = false
    @State private var errorMessage = ""
    @State private var showError = false

    private var email: String {
        Auth.auth().currentUser?.email ?? "No email available"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 90))
                    .foregroundColor(.teal)

                Text(email)
                    .font(.headline)

                Text("FindIt Member")
                    .foregroundColor(.secondary)

                Divider()

                Label("Lost and Found Community", systemImage: "person.3")
                    .padding()

                Spacer()

                Button(role: .destructive) {
                    showLogoutAlert = true
                } label: {
                    Label("Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                }
                .alert("Log Out?", isPresented: $showLogoutAlert) {
                    Button("Cancel", role: .cancel) { }

                    Button("Log Out", role: .destructive) {
                        do {
                            try Auth.auth().signOut()
                        } catch {
                            errorMessage = error.localizedDescription
                            showError = true
                        }
                    }
                } message: {
                    Text("Are you sure you want to log out?")
                }
            }
            .padding()
            .navigationTitle("Profile")
            .alert("FindIt", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
}
