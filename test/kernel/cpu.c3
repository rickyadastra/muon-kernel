module muon::test @test;

import arch::cpu;
import arch::cpu::cpuid;
import arch::random;

fn void cpu_cpuid_features() {
    test::@expect(cpuid::supported());

    AddressLength? maybeLen = cpuid::query_address_length();
    if (catch maybeLen) {
        test::@fail();
    } else {
		AddressLength len = maybeLen;
		test::@expect(len.physicalLength >= 32);
		test::@expect(len.virtualLength >= 48);
	}

    bool? hasFpu = cpuid::query_feature(CPUFeature.FPU_PRESENT);
    test::@expect((hasFpu ?? false) == true);

    bool? hasSse = cpuid::query_feature(CPUFeature.SSE_SUPPORT);
    test::@expect((hasSse ?? false) == true);

    bool? hasSse2 = cpuid::query_feature(CPUFeature.SSE2_SUPPORT);
    test::@expect((hasSse2 ?? false) == true);
}

fn void cpu_rflags_and_control_registers() {
    RFLAGSRegister rflags = cpu::read_rflags();
    // ID bit is set if CPUID was enabled
    test::@expect(rflags.id);

    uptr cr3 = cpu::read_cr3();
    test::@expect(cr3 != 0);
    // CR3 must be page-aligned (lower 12 bits zero)
    test::@expect((cr3 & 0xFFF) == 0);
}

fn void cpu_random_generator() {
    // If RDRAND is supported by CPU, it returns a value; otherwise returns RAND_NOT_AVAIL
    ulong? val = random::random();
    if (catch err = val) {
        test::@expect(err == random::RAND_NOT_AVAIL || err == random::RAND_FAIL);
    } else {
        // Successful random generation
        test::@expect(true);
    }
}
