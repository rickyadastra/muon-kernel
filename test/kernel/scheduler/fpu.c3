module muon::test;

import muon;
import muon::proc;

// TODO: re-enable after 0.6
// fn void scheduler_fpu() @test {
//     proc::spawn(&test::task_fpu_basic_arithmetic)!!;
//     proc::spawn(&test::task_fpu_accumulator)!!;
//     proc::spawn(&test::task_fpu_interleaved)!!;
//     proc::spawn(&test::task_fpu_double_precision)!!;
//     proc::spawn(&test::task_fpu_register_persistence)!!;
//     proc::spawn(&test::task_fpu_advanced_math)!!;
//     proc::spawn(&test::task_fpu_stress)!!;
//     proc::spawn(&test::task_fpu_division_chain)!!;
//     proc::spawn(&test::task_fpu_interleave_test_a)!!;
//     proc::spawn(&test::task_fpu_interleave_test_b)!!;
// }

// Task 1: Basic arithmetic operations test with verification
fn void task_fpu_basic_arithmetic() {
    log::printn("Starting basic arithmetic test");
    
    float a = 10.5f;
    float b = 3f;
    
    proc::yield();
    
    float sum = a + b;
    float mul = a * b;
    float div = a / b;
    
    proc::yield();

    test::@expect(sum > 13.49f && sum < 13.51f);
    test::@expect(mul > 31.49f && mul < 31.51f);
    test::@expect(div > 3.49f && div < 3.51f);
}

// Task 2: Accumulation test with yield between iterations
fn void task_fpu_accumulator() {
    log::printn("Starting accumulator test");
    
    float accumulator = 0.0f;
    float increment = 0.1f;
    
    for (int i = 0; i < 100; i++) {
        accumulator += increment;
        
        if (i % 10 == 0) {
            proc::yield();
        }
    }
    
    test::@expect(accumulator > 9.99f && accumulator < 10.01f);
}

// Task 3: Interleaved calculations test with yield
fn void task_fpu_interleaved() {
    log::printn("Starting interleaved test");
    
    float x = 5.5f;
    float y = 2.0f;
    
    proc::yield();
    
    float step1 = x * y;  // 11.0
    proc::yield();
    
    float step2 = step1 + 4.5f;  // 15.5
    proc::yield();
    
    float step3 = step2 / 5.0f;  // 3.1
    proc::yield();
    
    float result = step3 - 0.1f;  // 3.0
    
    test::@expect(result > 2.99f && result < 3.01f);
}

// Task 4: Double precision test
fn void task_fpu_double_precision() {
    log::printn("Starting double precision test");
    
    double a = 123.456789;
    double b = 987.654321;
    
    proc::yield();
    
    double sum = a + b;  // 1111.11111
    proc::yield();
    
    double product = a * b;  // 121932.631112635269
    proc::yield();
    
    double quotient = b / a;  // ~8.0
    
    test::@expect(sum > 1111.11 && sum < 1111.12);
    test::@expect(product > 121932.6 && product < 121932.7);
    test::@expect(quotient > 7.99 && quotient < 8.01);
}

// Task 5: FPU register persistence test across multiple yields
fn void task_fpu_register_persistence() {
    log::printn("Starting register persistence test");
    
    float reg0 = 1.1f;
    float reg1 = 2f;
    float reg2 = 3.3f;
    float reg3 = 4.4f;
    
    proc::yield();
    
    float checkpoint1 = reg0 + reg1 + reg2 + reg3;  // 10.8
    
    proc::yield();
    proc::yield();
    
    float checkpoint2 = reg0 + reg1 + reg2 + reg3;
    
    proc::yield();
    
    float result = (reg0 * reg1) + (reg2 * reg3);  // 2.2 + 14.52 = 16.72
    
    test::@expect(checkpoint1 > 10.79f && checkpoint1 < 10.81f);
    test::@expect(checkpoint2 > 10.79f && checkpoint2 < 11.81f);
    test::@expect(result > 16.71f && result < 16.73f);
}

// Task 6: Square root and power calculations test
fn void task_fpu_advanced_math() {
    log::printn("Starting advanced math test");
    
    float base = 16.0f;
    float exponent = 0.5f;
    
    proc::yield();
    
    float sqrt_result = base;
    for (int i = 0; i < 5; i++) {
        sqrt_result = (sqrt_result + base / sqrt_result) / 2.0f;
        proc::yield();
    }
    
    // sqrt(16) = 4.0
    test::@expect(sqrt_result > 3.99f && sqrt_result < 4.01f);
    
    proc::yield();
    
    float square = sqrt_result * sqrt_result;  // 16.0
    test::@expect(square > 15.99f && square < 16.01f);
}

// Task 7: Stress test with repeated calculations
fn void task_fpu_stress() {
    log::printn("Starting stress test");
    
    float running_total = 0.0f;
    float multiplier = 1.5f;
    
    for (int iteration = 0; iteration < 50; iteration++) {
        float temp = (float)iteration * multiplier;
        running_total += temp;
        
        if (iteration % 5 == 0) {
            proc::yield();
        }
    }
    
    test::@expect(running_total > 1837.4f && running_total < 1837.6f);
}

// Task 8: Successive divisions test with verification
fn void task_fpu_division_chain() {
    log::printn("Starting division chain test");
    
    float value = 1000.0f;
    float divisor = 2.0f;
    
    proc::yield();
    
    for (int i = 0; i < 5; i++) {
        value = value / divisor;
        proc::yield();
    }
    
    test::@expect(value > 31.24f && value < 31.26f);  
}

fn void task_fpu_interleave_test_a() {
    float value = 100.0f;
    
    log::printn("[Task A] Step 1: value = %f", value);
    proc::yield();
    
    log::printn("[Task A] Step 2: value = %f (expected 100.0)", value);
    
    value = value * 2.0f;
    proc::yield();
    
    log::printn("[Task A] Step 3: value = %f (expected 200.0)", value);
    
    test::@expect(value > 199.99f && value < 200.01f);
}

fn void task_fpu_interleave_test_b() {
    float value = 777.0f;
    
    log::printn("[Task B] Step 1: value = %f", value);
    proc::yield();
    
    value = value / 7.0f;  // 111.0
    log::printn("[Task B] Step 2: value = %f", value);
    proc::yield();
    
    log::printn("[Task B] Step 3: value = %f (expected 111.0)", value);
	test::@expect(value > 110.99f && value < 111.01f);
}
