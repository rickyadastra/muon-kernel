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

macro IrqSpinlock.@guarded(&self; @body()) {
	self.acquire();
	defer self.release();
	@body();
}

<*
	Temporary yields the internal lock without disabling the IRQ guard
	@require self.is_acquired() : "Lock was not previously acquired"
*>
macro IrqSpinlock.@yield(&self; @body()) {
	self.release();
	defer self.acquire();
	@body();
}

macro bool IrqSpinlock.is_acquired(&self) => self.lock.load() == spinlock::ACQUIRED;
