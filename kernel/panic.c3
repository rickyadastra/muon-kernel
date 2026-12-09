module muon;

import arch;
import muon::log @public;

bool inPanic @local = false;

macro bool is_in_panic() => inPanic;

macro panic(String message, String file = $$FILE, String function = $$FUNC, int line = $$LINE, bool backtrace = true) @noreturn {
	@panic_with_extra(message, file: file, function: function, line: (uint)line) {
		if (backtrace) {
			log::printp("\nBacktrace:\n");
			debug::print_backtrace();
		}
	};
}

macro @panic_with_extra(String message, String file = $$FILE, String function = $$FUNC, int line = $$LINE; @body()) {
	log::panic_unlock();

	if (inPanic == true) {
		log::printp("\nDOUBLE PANIC! Halting now.");
		arch::panic();
	} else {
		inPanic = true;
	}

	log::panic(message, file: file, function: function, line: (uint)line);
	@body();
	log::end_panic();
	arch::panic();
}

macro @wrap_panic(#func) {
    if (catch ex = #func) {
        log::error("Got fault %s during %s. Cannot continue, goodbye, world.", ex.description, $$FUNC);
        panic("init failed");
    }
}

// panicfn pointer definition for C3 builtin panic handler

fn void panic_fn(String message, String file = "", String function = "", int line = 0, String fmt = "", any[] args = {}) @private {
	panic(message, file, function, line);
}
