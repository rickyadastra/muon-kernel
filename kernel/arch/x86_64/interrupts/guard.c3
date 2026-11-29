module arch::interrupts::guard;

import arch::cpu;

typedef IntGuard = RFLAGSRegister;

macro IntGuard.disable(&self) {
	*(RFLAGSRegister*)self = cpu::read_rflags();
	cpu::disable_interrupts();
}

macro IntGuard.restore(&self) {
	if (((RFLAGSRegister)*self).interruptEnable) cpu::enable_interrupts();
}
