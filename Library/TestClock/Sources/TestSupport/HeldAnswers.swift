@MainActor
public final class HeldAnswers<Answer: Sendable> {
    private struct Counting {
        let asks: Int
        let reached: CheckedContinuation<Void, Never>
    }

    private var held: [Int: CheckedContinuation<Answer, Never>] = [:]
    private var counting: [Counting] = []
    public private(set) var asks = 0

    public init() {}

    public func answer() async -> Answer {
        await withCheckedContinuation { answering in
            asks += 1
            held[asks] = answering
            let reached = counting.filter { $0.asks <= asks }
            counting.removeAll { $0.asks <= asks }
            for waiting in reached {
                waiting.reached.resume()
            }
        }
    }

    public func asked(_ times: Int) async {
        guard asks < times else { return }
        await withCheckedContinuation { reached in
            counting.append(Counting(asks: times, reached: reached))
        }
    }

    public func give(_ answer: Answer, toAsk number: Int) {
        held.removeValue(forKey: number)?.resume(returning: answer)
    }
}
