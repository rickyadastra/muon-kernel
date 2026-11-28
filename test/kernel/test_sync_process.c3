module muon::test @test;

import muon::sync::semaphore;
import process::task;
import process;

fn void semaphore_value_and_signal() {
    Semaphore sem;
    sem.value.store(3);
    test::@expect(sem.value.load() == 3);

    // signal() on empty queue increments value
    sem.signal();
    test::@expect(sem.value.load() == 4);

    sem.signal();
    test::@expect(sem.value.load() == 5);
}

fn void semaphore_refcount() {
    Semaphore sem;
    sem.refcount.store(0);
    test::@expect(sem.get_ref_count() == 0);

    sem.track_ref();
    test::@expect(sem.get_ref_count() == 1);

    sem.track_ref();
    test::@expect(sem.get_ref_count() == 2);

    sem.drop_ref();
    test::@expect(sem.get_ref_count() == 1);

    sem.drop_ref();
    test::@expect(sem.get_ref_count() == 0);
}

fn void task_state_enum() {
    TaskState s = TaskState.READY;
    test::@expect(s == TaskState.READY);
    test::@expect(s != TaskState.RUNNING);
    test::@expect(s != TaskState.SUSPENDED);
    test::@expect(s != TaskState.BLOCKED);
    test::@expect(s != TaskState.TERMINATED);
}

fn void task_accounting_log() {
    TaskAccountingLog acct = {
        .turnaroundTime = 50.0,
        .responseTime = 5.0,
        .waitTime = 15.0,
        .burstTime = 35.0
    };

    test::@expect(acct.turnaroundTime == 50.0);
    test::@expect(acct.burstTime + acct.waitTime == acct.turnaroundTime);
}
