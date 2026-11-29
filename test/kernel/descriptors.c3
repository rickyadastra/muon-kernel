module muon::test @test;

import arch::cpu::gdt;
import arch::cpu::idt;
import arch::interrupts;

fn void gdt_segment_access_flags() {
    SegmentAccess kCode = gdt::segment_access_of(readable: true, executable: true, present: true);
    test::@expect(kCode.present);
    test::@expect(kCode.executable);
    test::@expect(kCode.readable);
    test::@expect(kCode.privilege_level == PrivilegeLevel.KERNEL);

    SegmentAccess uData = gdt::segment_access_of(writable: true, privilege_level: PrivilegeLevel.USER, present: true);
    test::@expect(uData.present);
    test::@expect(!uData.executable);
    test::@expect(uData.writable);
    test::@expect(uData.privilege_level == PrivilegeLevel.USER);
}

fn void gdt_descriptor_construction() {
    SegmentAccess access = gdt::segment_access_of(readable: true, executable: true, present: true);
    SegmentDescriptor desc = gdt::construct_descriptor(0x0, 0xFFFFF, access, SegmentType.CODE_64);

    test::@expect(desc.base_low == 0);
    test::@expect(desc.base_mid == 0);
    test::@expect(desc.base_high == 0);
    test::@expect(desc.limit_low == 0xFFFF);
    test::@expect(desc.limit_high == 0x0F);
    test::@expect(desc.access.present);
    test::@expect(desc.access.executable);
}

fn void gdt_selector_macros() {
    test::@expect(gdt::@segment_selector_of(0) == 0);
    test::@expect(gdt::@segment_selector_of(1) == 8);
    test::@expect(gdt::@segment_selector_of(2) == 16);

    test::@expect(gdt::@descriptor_of(0) == KnownDescriptor.NULL);
    test::@expect(gdt::@descriptor_of(8) == KnownDescriptor.KERNEL_CODE);
    test::@expect(gdt::@descriptor_of(16) == KnownDescriptor.KERNEL_DATA);
}

fn void idt_constants_and_vectors() {
    test::@expect(idt::IDT_ENTRIES == 256);
    test::@expect(interrupts::EXCEPTIONS == 22);

    test::@expect(KnownInterrupt.DIVISION_ERROR.num == 0);
    test::@expect(KnownInterrupt.BREAKPOINT.num == 3);
    test::@expect(KnownInterrupt.DOUBLE_FAULT.num == 8);
    test::@expect(KnownInterrupt.GENERAL_PROTECTION.num == 13);
    test::@expect(KnownInterrupt.PAGE_FAULT.num == 14);
    test::@expect(KnownInterrupt.APIC_TIMER.num == 0x30);
    test::@expect(KnownInterrupt.SPURIOUS_INTERRUPT.num == 0xFF);
}
