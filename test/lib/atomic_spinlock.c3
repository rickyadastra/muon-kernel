module muon::test @test;

import std::atomic;
import std::lock::spinlock;

fn void atomic_load_and_store() {
    Atomic{usz} val;
    val.store(100);
    test::@expect(val.load() == 100);

    val.store(250, ordering: AtomicOrdering.RELAXED);
    test::@expect(val.load(ordering: AtomicOrdering.RELAXED) == 250);
}

fn void atomic_arithmetic() {
    Atomic{usz} val;
    val.store(50);

    usz oldAdd = val.add(25);
    test::@expect(oldAdd == 50);
    test::@expect(val.load() == 75);

    usz oldSub = val.sub(15);
    test::@expect(oldSub == 75);
    test::@expect(val.load() == 60);

    val.increment();
    test::@expect(val.load() == 61);

    val.decrement();
    test::@expect(val.load() == 60);
}

fn void atomic_compare_exchange() {
    Atomic{uint} val;
    val.store(10);

    // Successful exchange: expected 10, write 20
    uint oldVal = val.compare_exchange(10u, 20u);
    test::@expect(oldVal == 10);
    test::@expect(val.load() == 20);

    // Failed exchange: expected 10, current is 20
    uint failedVal = val.compare_exchange(10u, 30u);
    test::@expect(failedVal == 20);
    test::@expect(val.load() == 20);
}

fn void spinlock_acquire_and_release() {
    Spinlock lock;
    lock.store(spinlock::AVAILABLE);

    lock.acquire();
    test::@expect(lock.load(ordering: AtomicOrdering.RELAXED) == spinlock::ACQUIRED);

    lock.release();
    test::@expect(lock.load(ordering: AtomicOrdering.RELAXED) == spinlock::AVAILABLE);
}
