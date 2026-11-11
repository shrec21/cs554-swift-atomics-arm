import Synchronization

@inline(never)
func thread1(_ x: borrowing Atomic<Int>, _ y: borrowing Atomic<Int>) -> Int {
    let r0 = x.load(ordering: .relaxed)
    y.store(1, ordering: .relaxed)
    return r0
}

@inline(never)
func thread2(_ x: borrowing Atomic<Int>, _ y: borrowing Atomic<Int>) -> Int {
    let r1 = y.load(ordering: .relaxed)
    x.store(1, ordering: .relaxed)
    return r1
}
