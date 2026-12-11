module muon;

import arch;
import muon::proc;

fn void kmain(BootContext* ctx) {
	debug::init(ctx.debug)!!;

    arch::init(ctx);
	debug::load_symbols(ctx.modules);
    object::init();

    muon::@wrap_panic(scheduler::init(ctx.stack));

	$if $defined(test::run_all):
		scheduler::start();
		test::run_all_and_exit($$TEST_NAMES);
	$else
    	muon::init();
		scheduler::start();
		idle();
	$endif
}

fn void init() {
    Handle handle = proc::spawn((EntryPointFn)&test)!!;
    proc::detach(handle)!!;

    log::info("Muon init complete");
}

fn void test(SpawnInfo* info) {
    log::info("task 2 says hello world");

    Handle child = proc::create(proc::@entry_void_to_int(&test2))!!;

    proc::sleep_ms(2000)!!;
    log::info("task 2 will start task 3 and wait for it...");
    proc::start(child)!!;
    int st = proc::wait(child)!!;

    log::info("task 2 says goodbye (task 3 terminated with code %d)", st);
}

fn void test2(SpawnInfo* info) {
    log::info("task 3 greets y'all! i'm gonna take a nap");
    proc::sleep_ms(3000)!!;

    log::info("task 3 woke up, gm and goodbye");
}

fn void idle() @local {
    while (true) arch::cpu::idle();
}
