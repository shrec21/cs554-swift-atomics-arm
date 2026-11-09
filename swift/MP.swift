import Synchronization

@inline(never)
func writer(_ x: borrowing Atomic<Int>, _ y: borrowing Atomic<Int>) {
    x.store(1, ordering: .relaxed)
    y.store(1, ordering: .releasing)
}

@inline(never)
func reader(_ x: borrowing Atomic<Int>, _ y: borrowing Atomic<Int>) -> (Int, Int) {
    let r0 = y.load(ordering: .acquiring)
    let r1 = x.load(ordering: .relaxed)
    return (r0, r1)
}
