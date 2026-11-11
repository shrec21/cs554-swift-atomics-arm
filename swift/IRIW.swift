import Synchronization

@inline(never)
func writer(_ a: borrowing Atomic<Int>) {
    a.store(1, ordering: .releasing)
}

@inline(never)
func reader(_ a: borrowing Atomic<Int>, _ b: borrowing Atomic<Int>) -> (Int, Int) {
    let r0 = a.load(ordering: .acquiring)
    let r1 = b.load(ordering: .acquiring)
    return (r0, r1)
}
