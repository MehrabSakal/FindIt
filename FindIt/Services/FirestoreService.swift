
import Foundation
import FirebaseFirestore
import FirebaseAuth

final class FirestoreService {

    // MARK: - Singleton

    static let shared = FirestoreService()

    private let db = Firestore.firestore()

    private init() {}


    // MARK: - Save User Profile

    func saveUserProfile(
        uid: String,
        fullName: String,
        email: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {

        // Make sure the logged-in user owns this profile.
        guard Auth.auth().currentUser?.uid == uid else {
            completion(.failure(FirestoreServiceError.unauthorized))
            return
        }

        let userRef = db.collection("users").document(uid)

        userRef.getDocument { snapshot, error in

            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            var userData: [String: Any] = [
                "uid": uid,
                "fullName": fullName,
                "email": email,
                "updatedAt": FieldValue.serverTimestamp()
            ]

            // Set createdAt only when the profile is first created.
            if snapshot?.exists != true {
                userData["createdAt"] = FieldValue.serverTimestamp()
            }

            userRef.setData(userData, merge: true) { error in

                DispatchQueue.main.async {

                    if let error = error {
                        completion(.failure(error))
                    } else {
                        completion(.success(()))
                    }
                }
            }
        }
    }


    // MARK: - Create Lost or Found Item

    func createItem(
        title: String,
        description: String,
        category: String,
        itemType: String,
        ownerId: String,
        completion: @escaping (Result<String, Error>) -> Void
    ) {

        // Validate the logged-in user.
        guard Auth.auth().currentUser?.uid == ownerId else {
            completion(.failure(FirestoreServiceError.unauthorized))
            return
        }

        // Validate item type.
        guard itemType == "lost" || itemType == "found" else {
            completion(.failure(FirestoreServiceError.invalidItemType))
            return
        }

        // Validate required fields.
        guard
            !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            !category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            completion(.failure(FirestoreServiceError.invalidInput))
            return
        }

        let itemData: [String: Any] = [
            "title": title,
            "description": description,
            "category": category,
            "itemType": itemType,
            "ownerId": ownerId,
            "createdAt": FieldValue.serverTimestamp()
        ]

        // Generate a document ID.
        let document = db.collection("items").document()

        document.setData(itemData) { error in

            DispatchQueue.main.async {

                if let error = error {
                    completion(.failure(error))
                } else {
                    // Return the actual Firestore document ID.
                    completion(.success(document.documentID))
                }
            }
        }
    }


    // MARK: - Fetch All Items

    func fetchItems(
        completion: @escaping (Result<[FindItItem], Error>) -> Void
    ) {

        guard Auth.auth().currentUser != nil else {
            completion(.failure(FirestoreServiceError.unauthorized))
            return
        }

        db.collection("items")
            .order(by: "createdAt", descending: true)
            .limit(to: 50)
            .getDocuments { snapshot, error in

                if let error = error {
                    DispatchQueue.main.async {
                        completion(.failure(error))
                    }
                    return
                }

                guard let documents = snapshot?.documents else {
                    DispatchQueue.main.async {
                        completion(.success([]))
                    }
                    return
                }

                let items: [FindItItem] = documents.compactMap { document in

                    let data = document.data()

                    guard
                        let title = data["title"] as? String,
                        let description = data["description"] as? String,
                        let category = data["category"] as? String,
                        let itemType = data["itemType"] as? String,
                        let ownerId = data["ownerId"] as? String
                    else {
                        return nil
                    }

                    let timestamp = data["createdAt"] as? Timestamp

                    return FindItItem(
                        id: document.documentID,
                        title: title,
                        description: description,
                        category: category,
                        itemType: itemType,
                        ownerId: ownerId,
                        createdAt: timestamp?.dateValue() ?? Date()
                    )
                }

                DispatchQueue.main.async {
                    completion(.success(items))
                }
            }
    }


    // MARK: - Fetch Items By User

    func fetchMyItems(
        ownerId: String,
        completion: @escaping (Result<[FindItItem], Error>) -> Void
    ) {

        guard Auth.auth().currentUser?.uid == ownerId else {
            completion(.failure(FirestoreServiceError.unauthorized))
            return
        }

        db.collection("items")
            .whereField("ownerId", isEqualTo: ownerId)
            .order(by: "createdAt", descending: true)
            .limit(to: 50)
            .getDocuments { snapshot, error in

                if let error = error {
                    DispatchQueue.main.async {
                        completion(.failure(error))
                    }
                    return
                }

                guard let documents = snapshot?.documents else {
                    DispatchQueue.main.async {
                        completion(.success([]))
                    }
                    return
                }

                let items: [FindItItem] = documents.compactMap { document in

                    let data = document.data()

                    guard
                        let title = data["title"] as? String,
                        let description = data["description"] as? String,
                        let category = data["category"] as? String,
                        let itemType = data["itemType"] as? String,
                        let ownerId = data["ownerId"] as? String
                    else {
                        return nil
                    }

                    let timestamp = data["createdAt"] as? Timestamp

                    return FindItItem(
                        id: document.documentID,
                        title: title,
                        description: description,
                        category: category,
                        itemType: itemType,
                        ownerId: ownerId,
                        createdAt: timestamp?.dateValue() ?? Date()
                    )
                }

                DispatchQueue.main.async {
                    completion(.success(items))
                }
            }
    }


    // MARK: - Update Item

    func updateItem(
        itemId: String,
        title: String,
        description: String,
        category: String,
        itemType: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {

        guard Auth.auth().currentUser != nil else {
            completion(.failure(FirestoreServiceError.unauthorized))
            return
        }

        guard itemType == "lost" || itemType == "found" else {
            completion(.failure(FirestoreServiceError.invalidItemType))
            return
        }

        guard
            !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            !category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            completion(.failure(FirestoreServiceError.invalidInput))
            return
        }

        let updatedData: [String: Any] = [
            "title": title,
            "description": description,
            "category": category,
            "itemType": itemType
        ]

        db.collection("items")
            .document(itemId)
            .updateData(updatedData) { error in

                DispatchQueue.main.async {

                    if let error = error {
                        completion(.failure(error))
                    } else {
                        completion(.success(()))
                    }
                }
            }
    }


    // MARK: - Delete Item

    func deleteItem(
        itemId: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {

        guard Auth.auth().currentUser != nil else {
            completion(.failure(FirestoreServiceError.unauthorized))
            return
        }

        db.collection("items")
            .document(itemId)
            .delete { error in

                DispatchQueue.main.async {

                    if let error = error {
                        completion(.failure(error))
                    } else {
                        completion(.success(()))
                    }
                }
            }
    }
}


// MARK: - Firestore Errors

enum FirestoreServiceError: LocalizedError {

    case unauthorized
    case invalidItemType
    case invalidInput

    var errorDescription: String? {

        switch self {

        case .unauthorized:
            return "You are not authorized to perform this operation."

        case .invalidItemType:
            return "Item type must be either Lost or Found."

        case .invalidInput:
            return "Please fill in all required fields."
        }
    }
}
