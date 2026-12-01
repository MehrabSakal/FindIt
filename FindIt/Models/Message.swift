
import Foundation
import FirebaseFirestore

struct Message: Identifiable {
    let id: String
    let senderId: String
    let text: String
    let createdAt: Date
}
