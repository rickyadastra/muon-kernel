module muon;

import arch;
import muon::boot;
import std::nolibc::runtime;
import std::core::env;

BootContext bootCtx @local;

fn void kstart(void* bootParam) @export("kstart") {
    runtime::init_runtime();
    log::init();

	boot::@to_boot_context(bootCtx, bootParam);
	if (bootCtx.bootloader == UNKNOWN) muon::panic("Unknown bootloader, halting");

    muon::kmain(&bootCtx);
    
    muon::panic("muon::kmain() returned");
}
