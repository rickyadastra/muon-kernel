module muon::test;

import muon;
import process;

// TODO: re-enable after 0.6
// fn void scheduler_basics() @test {
// 	process::spawn(&test::task_simple_counter)!!;
//     process::spawn(&test::task_spawner)!!;
//     process::spawn(&test::task_intensive_loop)!!;
//     process::spawn(&test::task_quick_exit)!!;
//     process::spawn(&test::task_conditional_logic)!!;
//     process::spawn(&test::task_switch_logic)!!;
//     process::spawn(&test::task_yield_stress)!!;
// }

// Task 1: Simple counter with periodic yield
fn void task_simple_counter() {
    int counter = 0;
    while (counter < 100) {
        log::printn("Task Simple Counter: %d", counter);
        counter++;
        process::yield();
    }
    log::printn("Task Simple Counter completed");
}

// Task 2: Intensive loop with sporadic yield
fn void task_intensive_loop() {
    int result = 0;
    for (int i = 0; i < 1000; i++) {
        result += i * 2;
        if (i % 50 == 0) {
            log::printn("Task Intensive Loop: iteration %d, result %d", i, result);
            process::yield();
        }
    }
    log::printn("Task Intensive Loop completed with result: %d", result);
}

// Task 3: Immediate termination
fn void task_quick_exit() {
    log::printn("Task Quick Exit: started and terminated immediately");
}

// Task 4: Spawn child tasks
fn void task_spawner() {
    log::printn("Task Spawner: creating 3 child tasks");
    process::spawn(&task_child_1)!!;
    process::yield();
    process::spawn(&task_child_2)!!;
    process::yield();
    process::spawn(&task_child_3)!!;
    log::printn("Task Spawner: all child tasks created");
}

fn void task_child_1() {
    for (int i = 0; i < 10; i++) {
        log::printn("  Child 1: step %d", i);
        process::yield();
    }
}

fn void task_child_2() {
    for (int i = 0; i < 15; i++) {
        log::printn("  Child 2: step %d", i);
        process::yield();
    }
}

fn void task_child_3() {
    for (int i = 0; i < 5; i++) {
        log::printn("  Child 3: step %d", i);
        process::yield();
    }
}

// Task 5: Complex conditional operations
fn void task_conditional_logic() {
    int state = 0;
    int iterations = 0;
    
    while (iterations < 50) {
        if (state == 0) {
            log::printn("Task Conditional: INITIAL state");
            state = 1;
        } else if (state == 1) {
            log::printn("Task Conditional: INTERMEDIATE state");
            state = 2;
        } else if (state == 2) {
            log::printn("Task Conditional: ADVANCED state");
            state = 3;
        } else {
            log::printn("Task Conditional: FINAL state, reset");
            state = 0;
        }
        iterations++;
        process::yield();
    }
}

// Task 6: Switch with multiple conditions
fn void task_switch_logic() {
    for (int mode = 0; mode < 20; mode++) {
        int result = mode % 5;
        switch (result) {
            case 0:
                log::printn("Task Switch: mode ZERO [%d]", mode);
            case 1:
                log::printn("Task Switch: mode ONE [%d]", mode);
            case 2:
                log::printn("Task Switch: mode TWO [%d]", mode);
            case 3:
                log::printn("Task Switch: mode THREE [%d]", mode);
            case 4:
                log::printn("Task Switch: mode FOUR [%d]", mode);
            default:
                log::printn("Task Switch: UNKNOWN mode [%d]", mode);
        }
        process::yield();
    }
}

// Task 7: Recursive spawning (stress test)
fn void task_recursive_spawner() {
    log::printn("Recursive Spawner: level 0");
    process::spawn(&task_recursive_level_1)!!;
    for (int i = 0; i < 5; i++) {
        process::yield();
    }
}

fn void task_recursive_level_1() {
    log::printn("Recursive Spawner: level 1");
    process::spawn(&task_recursive_level_2)!!;
    for (int i = 0; i < 3; i++) {
        process::yield();
    }
}

fn void task_recursive_level_2() {
    log::printn("Recursive Spawner: level 2 (leaf)");
    for (int i = 0; i < 5; i++) {
        log::printn("  Level 2: iteration %d", i);
        process::yield();
    }
}

// Task 8: Rapid yield/work alternation
fn void task_yield_stress() {
    for (int i = 0; i < 200; i++) {
        int dummy_work = i * i;
        process::yield();
        if (i % 20 == 0) {
            log::printn("Task Yield Stress: checkpoint %d", i);
        }
    }
    log::printn("Task Yield Stress completed");
}

// Task 12: Multiple task coordinator
fn void task_coordinator() {
    log::printn("Coordinator: system startup");
    
    process::spawn(&task_worker_a)!!;
    process::yield();
    process::spawn(&task_worker_b)!!;
    process::yield();
    process::spawn(&task_worker_c)!!;
    
    for (int i = 0; i < 20; i++) {
        log::printn("Coordinator: checkpoint %d", i);
        process::yield();
    }
    
    log::printn("Coordinator: system shutdown");
}

fn void task_worker_a() {
    for (int i = 0; i < 8; i++) {
        log::printn("  Worker A: processing %d", i);
        process::yield();
    }
}

fn void task_worker_b() {
    for (int i = 0; i < 12; i++) {
        log::printn("  Worker B: processing %d", i);
        process::yield();
    }
}

fn void task_worker_c() {
    for (int i = 0; i < 6; i++) {
        log::printn("  Worker C: processing %d", i);
        process::yield();
    }
}
