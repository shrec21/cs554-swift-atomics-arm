import Synchronization

@inline(never)
func thread1(_ x: borrowing Atomic<Int>, _ y: borrowing Atomic<Int>) -> Int {
    x.store(1, ordering: .sequentiallyConsistent)
    return y.load(ordering: .sequentiallyConsistent)
}

@inline(never)
func thread2(_ x: borrowing Atomic<Int>, _ y: borrowing Atomic<Int>) -> Int {
    y.store(1, ordering: .sequentiallyConsistent)
    return x.load(ordering: .sequentiallyConsistent)
}
