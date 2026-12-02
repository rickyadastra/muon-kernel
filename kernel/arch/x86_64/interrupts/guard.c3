module arch::interrupts::guard;

import arch::cpu;

typedef IrqGuard = RFLAGSRegister;

macro IrqGuard.disable(&self) {
	*(RFLAGSRegister*)self = cpu::read_rflags();
	cpu::disable_interrupts();
}

macro IrqGuard.restore(&self) {
	if (((RFLAGSRegister)*self).interruptEnable) cpu::enable_interrupts();
}
