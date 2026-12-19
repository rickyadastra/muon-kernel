module muon::dev::timing::tsc;

import arch::cpu, arch::mem;
import muon::dev::timing @public, muon::dev::timing::hpet @public;
import muon::log;

struct TscTimeSource (TimeSource) {
	double frequency;
}

fn KernelTime TscTimeSource.read(&self) @dynamic => cpu::read_tsc();
fn double TscTimeSource.get_frequency(&self) @dynamic => self.frequency;

fn KernelTime TscTimeSource.delta_to(&self, KernelTime deadline) @dynamic {
	KernelTime cur = self.read();
	if (deadline > cur) return deadline - cur;
	return 0;
}

TscTimeSource* tscSource @private;

fn double get_tsc_frequency_with_hpet() {
    ulong hpetStart = hpet::hpetSource.read();
    ulong hpetDelta = hpet::@femto_to_ticks((usz)10e12);
    
    ulong tscStart = cpu::read_tsc();
    while (hpet::hpetSource.read() <= hpetStart+hpetDelta) arch::cpu::pause();
    ulong tscEnd = cpu::read_tsc();

    ulong tscDelta = tscEnd-tscStart;
    return (tscDelta * hpet::hpetSource.frequency) / (double)hpetDelta;
}

fn bool init_tsc_timesource() {
	tscSource = (TscTimeSource*)mem::alloc(TscTimeSource::size);
	tscSource.frequency = get_tsc_frequency_with_hpet();
    log::debug("TSC frequency: %f GHz", tscSource.frequency / 1e9);

	timing::timeSource = tscSource;
	timing::bootTime = tscSource.read();

	if (try b = cpuid::query_invariant_tsc() && !b) {
		log::warn("Invariant TSC is not supported, speed may depend on core frequency and power states");
	}

	return true;
}
