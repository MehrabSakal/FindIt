import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

final class AuthService {

    // Shared instance for existing files that call AuthService.shared.
    static let shared = AuthService()

    private let auth = Auth.auth()
    private let db = Firestore.firestore()

    // MARK: - REGISTER

    func register(
        fullName: String,
        email: String,
        password: String,
        completion: @escaping (Result<User, Error>) -> Void
    ) {
        let cleanName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let projectID = FirebaseApp.app()?.options.projectID ?? "UNKNOWN"
        print("========== FINDIT REGISTRATION ==========")
        print("Firebase project ID: \(projectID)")
        print("Registration email: \(cleanEmail)")

        auth.createUser(withEmail: cleanEmail, password: password) { [db] result, error in

            if let error = error {
                let nsError = error as NSError
                print("FINDIT AUTH REGISTRATION FAILED")
                print("Error domain: \(nsError.domain)")
                print("Error code: \(nsError.code)")
                print("Error message: \(nsError.localizedDescription)")
                completion(.failure(error))
                return
            }

            guard let user = result?.user else {
                completion(.failure(AuthServiceError.missingCreatedUser))
                return
            }

            print("FINDIT AUTH ACCOUNT CREATED. UID: \(user.uid)")

            // Save the user's profile in Firestore after Authentication succeeds.
            let profileData: [String: Any] = [
                "uid": user.uid,
                "fullName": cleanName,
                "email": cleanEmail,
                "createdAt": FieldValue.serverTimestamp(),
                "updatedAt": FieldValue.serverTimestamp()
            ]

            db.collection("users").document(user.uid).setData(profileData, merge: true) { profileError in

                if let profileError = profileError {
                    print("AUTH ACCOUNT EXISTS, BUT FIRESTORE PROFILE SAVE FAILED")
                    print("Firestore error: \(profileError.localizedDescription)")

                    completion(.failure(
                        AuthServiceError.profileSaveFailed(profileError.localizedDescription)
                    ))
                    return
                }

                // Display name is helpful but is not allowed to block registration.
                let request = user.createProfileChangeRequest()
                request.displayName = cleanName
                request.commitChanges { displayNameError in
                    if let displayNameError = displayNameError {
                        print("Display name update warning: \(displayNameError.localizedDescription)")
                    }

                    print("FINDIT REGISTRATION COMPLETED. UID: \(user.uid)")
                    completion(.success(user))
                }
            }
        }
    }

    // MARK: - LOGIN

    func login(
        email: String,
        password: String,
        completion: @escaping (Result<User, Error>) -> Void
    ) {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        auth.signIn(withEmail: cleanEmail, password: password) { [weak self] result, error in

            if let error = error {
                let nsError = error as NSError
                print("FINDIT LOGIN FAILED: \(nsError.domain) / \(nsError.code)")
                print(nsError.localizedDescription)
                completion(.failure(error))
                return
            }

            guard let user = result?.user else {
                completion(.failure(AuthServiceError.missingLoggedInUser))
                return
            }

            print("FINDIT LOGIN SUCCESS. UID: \(user.uid)")

            // Repair/create the Firestore profile for older accounts too.
            self?.ensureUserProfile(for: user) { profileError in
                if let profileError = profileError {
                    // Do not break a valid Authentication login because of a
                    // profile-write problem. The exact error remains in Xcode logs.
                    print("Could not repair Firestore user profile: \(profileError.localizedDescription)")
                }

                completion(.success(user))
            }
        }
    }

    // MARK: - CREATE OR REPAIR USER PROFILE

    private func ensureUserProfile(
        for user: User,
        completion: @escaping (Error?) -> Void
    ) {
        let userRef = db.collection("users").document(user.uid)
        let fallbackName = user.displayName
            ?? user.email?.components(separatedBy: "@").first
            ?? "FindIt User"

        userRef.getDocument { snapshot, readError in
            if let readError = readError {
                completion(readError)
                return
            }

            var profileData: [String: Any] = [
                "uid": user.uid,
                "email": user.email ?? "",
                "updatedAt": FieldValue.serverTimestamp()
            ]

            if snapshot?.exists != true {
                profileData["fullName"] = fallbackName
                profileData["createdAt"] = FieldValue.serverTimestamp()
            } else if snapshot?.data()?["fullName"] == nil {
                profileData["fullName"] = fallbackName
            }

            userRef.setData(profileData, merge: true, completion: completion)
        }
    }

    // MARK: - RESET PASSWORD

    func resetPassword(
        email: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        auth.sendPasswordReset(withEmail: cleanEmail) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }

    // MARK: - LOGOUT

    func logout() throws {
        try auth.signOut()
    }
}

enum AuthServiceError: LocalizedError {
    case missingCreatedUser
    case missingLoggedInUser
    case profileSaveFailed(String)

    var errorDescription: String? {
        switch self {
        case .missingCreatedUser:
            return "Firebase did not return a user after registration. Check the Xcode console and Firebase project configuration."
        case .missingLoggedInUser:
            return "Firebase did not return a user after login."
        case .profileSaveFailed(let details):
            return "Your Firebase Authentication account WAS created, but its Firestore profile could not be saved. You can still log in with this account. Firestore says: \(details)"
        }
    }
}
