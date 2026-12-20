module arch::cpu::tss;

import arch::cpu::gdt;

TaskStateSegment tss @private;

const usz IST_SIZE = 4; // in pages
alias IntStack = char[IST_SIZE*0x1000];

IntStack ist1 @local @align(16); // #DF
IntStack ist2 @local @align(16); // #PF
IntStack ist3 @local @align(16); // NMI
IntStack ist4 @local @align(16); // #MC
IntStack ist5 @local @align(16); // #DB

<*
	@require (uptr)&#stack & 0xful == 0
*>
macro uptr @get_stack_top(IntStack #stack) @local => (uptr)(&#stack) + IST_SIZE*0x1000; 

fn TSSDescriptor construct_descriptor(uptr base, uint limit, SegmentAccess access, SegmentType type) {
    return {
        .segment = gdt::construct_descriptor(base, limit, access, type),
        .base_higher = (base >> 32) & 0xffffffff,
        .reserved = 0
    };
}

fn void setup(TSSDescriptor* tssd, uptr kernelStack) {
    tss.iopb = TaskStateSegment::size;
    tss.rsp0 = kernelStack;
    tss.ist1 = @get_stack_top(ist1);
    tss.ist2 = @get_stack_top(ist2);
    tss.ist3 = @get_stack_top(ist3);
    tss.ist4 = @get_stack_top(ist4);
    tss.ist5 = @get_stack_top(ist5);
    
    *tssd = construct_descriptor(
        (uptr)&tss, TaskStateSegment::size - 1,
        gdt::segment_access_of(sysType: TSS_64_AVAIL, type: SYSTEM, privilege_level: KERNEL, present: true),
        SegmentType.TSS
    );
}

fn void install() @inline {
    tss_load();
}

fn void tss_load() {
    asm {
        movw $ax, (gdt::@segment_selector_of(gdt::GDT_ENTRIES));
    }
    asm("ltr %ax");
}

fn void set_rsp0(uptr stack) @inline {
	tss.rsp0 = stack;
}
