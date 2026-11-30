module muon::sync::irq_spinlock;

import std::lock::spinlock;
import arch::interrupts::guard;

struct IrqSpinlock {
	Spinlock lock;
	IrqGuard guard;
}

macro void IrqSpinlock.acquire(&self) {
	self.guard.disable();
	self.lock.acquire();
}

macro void IrqSpinlock.release(&self) {
	self.lock.release();
	self.guard.restore();
}
