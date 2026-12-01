
import Foundation
import FirebaseFirestore

struct Chat: Identifiable {
    let id: String
    let participants: [String]
    let participantNames: [String: String]
    let lastMessage: String
    let updatedAt: Date
}
