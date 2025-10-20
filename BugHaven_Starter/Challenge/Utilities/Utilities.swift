
import Foundation
import Combine

final class CancelableBag {
    var cancellables: Set<AnyCancellable> = []
    
    func cancelAll() {
        cancellables.forEach { $0.cancel() }
        cancellables.removeAll()
    }
}

// Helps simulate flaky network timing
enum NetworkDelay {
    static func randomDelay(_ range: ClosedRange<Double> = 0.1...0.8) async {
        let ms = UInt64(Double(NSEC_PER_SEC) * Double.random(in: range))
        try? await Task.sleep(nanoseconds: ms)
    }
}
