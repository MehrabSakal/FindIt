
import Foundation
import FirebaseFirestore

struct FindItItem: Identifiable {

    let id: String
    let title: String
    let description: String
    let category: String
    let itemType: String
    let ownerId: String
    let imageURL: String
    let location: String
    let createdAt: Date

    init(
        id: String,
        title: String,
        description: String,
        category: String,
        itemType: String,
        ownerId: String,
        imageURL: String = "",
        location: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.itemType = itemType
        self.ownerId = ownerId
        self.imageURL = imageURL
        self.location = location
        self.createdAt = createdAt
    }

    init?(document: QueryDocumentSnapshot) {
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

        self.id = document.documentID
        self.title = title
        self.description = description
        self.category = category
        self.itemType = itemType
        self.ownerId = ownerId
        self.imageURL = data["imageURL"] as? String ?? ""
        self.location = data["location"] as? String ?? ""
        self.createdAt =
            (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
    }
}
