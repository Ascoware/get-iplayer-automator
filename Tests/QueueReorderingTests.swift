import Cocoa

private final class QueueItem: NSObject, NSCopying {
    let name: String

    init(_ name: String) {
        self.name = name
    }

    func copy(with zone: NSZone? = nil) -> Any {
        return QueueItem(name)
    }
}

private final class QueueModel: NSObject {
    @objc dynamic var items = NSMutableArray()
}

@main
struct QueueReorderingTests {
    static func main() {
        var checks = 0
        var failures = 0

        // Cover every selection and drop boundary in a six-item queue,
        // including disjoint selections and drops inside the selection.
        for bound in [false, true] {
            for copying in [false, true] {
                for mask in 0..<(1 << 6) {
                    let indexes = IndexSet((0..<6).filter { mask & (1 << $0) != 0 })
                    for destination in 0...6 {
                        let original = (0..<6).map { QueueItem(String($0)) }
                        let controller = RSRTVArrayController()
                        let model = QueueModel()
                        if bound {
                            model.items = NSMutableArray(array: original)
                            controller.bind(.contentArray, to: model, withKeyPath: "items", options: nil)
                        } else {
                            controller.content = NSMutableArray(array: original)
                        }

                        let selected = indexes.map { original[$0] }
                        var expected = original
                        let insertion: Int
                        if copying {
                            insertion = destination
                            controller.copyObjectsInArrangedObjects(from: indexes, to: destination)
                        } else {
                            insertion = destination - indexes.filter { $0 < destination }.count
                            expected = original.enumerated().filter { !indexes.contains($0.offset) }.map { $0.element }
                            controller.moveObjectsInArrangedObjects(from: indexes, to: destination)
                        }
                        expected.insert(contentsOf: selected, at: insertion)

                        let actual = controller.arrangedObjects as! [QueueItem]
                        let namesMatch = actual.map { $0.name } == expected.map { $0.name }
                        let identitiesMatch = actual.count == expected.count && zip(actual.indices, actual).allSatisfy { index, item in
                            if copying && (insertion..<(insertion + selected.count)).contains(index) {
                                return !original.contains { $0 === item }
                            }
                            return item === expected[index]
                        }
                        let boundItems = model.items as! [QueueItem]
                        let bindingMatches = !bound || (boundItems.count == actual.count && zip(boundItems, actual).allSatisfy { $0 === $1 })
                        checks += 1
                        if !namesMatch || !identitiesMatch || !bindingMatches {
                            failures += 1
                            if failures <= 5 {
                                print("FAIL: bound=\(bound), copy=\(copying), selection=\(indexes.map { $0 }), drop=\(destination): \(actual.map { $0.name }), expected \(expected.map { $0.name })")
                            }
                        }
                        if bound {
                            controller.unbind(.contentArray)
                        }
                    }
                }
            }
        }

        print("\(checks) queue reordering checks, \(failures) failures")
        exit(failures == 0 ? 0 : 1)
    }
}
