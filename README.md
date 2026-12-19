<p align="center">
  <img alt="Muon Kernel Logo" src="assets/logo.png" height=180 style="width: auto; max-width: 100%; object-fit: contain;"/>
  <br>
  A capability-based <b>C3 x86-64 microkernel</b>; an open-source personal and academic project.
  <br><br>
  <a href="https://c3-lang.org/"><img alt="Language C3" src="https://img.shields.io/badge/Language-C3-3381ff"></a>
  <a href="https://github.com/boyter/scc"><img alt="Total Lines" src="https://sloc.xyz/github/rickyadastra/muon-kernel"/></a>
  <a href="#milestones"><img alt="Language C3" src="https://img.shields.io/badge/Current_Milestone-0.4-white"></a>
  <br>
  <a href="https://github.com/rickyadastra/muon-kernel/actions/workflows/smoke_tests.yml"><img src="https://github.com/rickyadastra/muon-kernel/actions/workflows/smoke_tests.yml/badge.svg"></a>
</p>

## Features
- Physical and virtual memory manager via modern optimizations 
- Timer interrupt handling for kernel-wide event system
- Capability-based security model via opaque handles
- Pre-emptive round-robin scheduler with cooperation

## Milestones
The full milestone breakdown is available [here](MILESTONES.md).

- [x] 🚀 **Milestone 0** – Bootloader
- [x] 🏗️ **Milestone 0.1** – Foundations
- [x] 📗 **Milestone 0.2** – Memory Management
- [x] 🕹️ **Milestone 0.3** – Interrupts and Timing
- [x] 🐎 **Milestone 0.4** – Kernel mode scheduler (cooperative round-robin)
- [x] 🪨 **Milestone 0.5** – Consolidation
   - [x] Boson refactor to C3 (see [boson-bootloader](https://github.com/rickyadastra/boson-bootloader))
   - [x] Muon's repository refactor
   - [x] Boson's boot protocol refactor to be extensible
   - [x] Muon symbols extraction via script
   - [x] Improved kernel logging module
   - [x] DWARF Interpreter and stack unwinding
   - [x] Verbose in-kernel panic handler
   - [x] Integration tests framework
- [ ] 👥 **Milestone 0.6** – Userspace & System Calls
   - [ ] GDT user segments and MSR
   - [ ] Page table creation for user processes
   - [ ] System call dispatcher via `syscall`/`sysret`
   - [ ] Capability-based rights checking
- [ ] 💻 **Milestone 0.7** – Inter-Process Communication
   - [ ] IPC mechanisms (fast path, large data)
   - [ ] Dynamic allocation syscalls
   - [ ] Message passing IPC channels
   - [ ] **Shell as a userspace program**
   - [ ] **BASIC Interpreter PoC**
- [ ] 📁 **Milestone 0.8** – File System basics
   - [ ] Virtual File System (VFS) userspace daemon
   - [ ] Ramdisk loading via Boson and read-only FS
   - [ ] **BASIC I/O commands**
- [ ] 🚌 **Milestone 0.9** – Device Drivers basics   
   *Bus enumeration, xHCI and USB drivers, TBD*
- [ ] 🔌 **Milestone 0.10** – Basic networking   
   *Lightweight TCP/IP network daemon, TBD*

### Milestone 0.4 Highlights
[Milestone 0.4 - muon kernel shell](https://github.com/user-attachments/assets/808684f5-9305-41c7-af35-20fffe0cb870)

The video above shows muon kernel shell (mush) running on serial port COM3 on QEMU. The port is linked to PTY and available for minicom (or any other terminal emulator) on `/dev/pts/X` where X is chosen by QEMU based on available pseudo-terminal endpoints. 

The shell itself is an independent process and recognizes many commands such as `clear`, `help`, `time`, `sleep` and more as shown in the `help` command output. Most notable commands are: 
- `time` that demonstrates the internal wallclock being updated every second
- `rand` that generates a [hardware-backed random number](https://en.wikipedia.org/wiki/Hardware_random_number_generator) via the `rdrand` instruction
- `spawner` that creates up to 4 child processes that prints "Hello world" to the terminal output

After the shell starts a program (one of `sleep`, `spawner` or `time`) it waits for the new task to terminate and return before resuming execution, ensuring no time slices are assigned to it.

> [!NOTE]
> As for now, the shell can only shutdown QEMU and VirtualBox.

You can explore the shell code [here](https://github.com/rickyadastra/muon-kernel/tree/demo/kernel-shell/kernel/src/demo).

## Getting Started
### Requirements
On Ubuntu 24.04, install [`c3c`](https://c3-lang.org/getting-started/prebuilt-binaries/#installing-on-ubuntu) by following the official guide, and the tools required to build and run the image using the folllowing command:
```sh
sudo apt install mtools qemu-systems-x86 ovmf
```
To run QEMU with KVM acceleration, enable KVM and ensure your user has access to `/dev/kvm`. If you're using WSL2, follow this [KVM setup guide](https://serverfault.com/a/1115773).

### Prepare the Bootloader
- **Boson Bootloader**: make sure you have cloned the Boson Bootloader submodule ([`boot/boson`](boot/boson)) and you have installed all the required dependencies. 

*Other bootloaders are not supported at the moment.*

### Compile and Run
The compilation pass is executed by C3's project system.
The Makefile orchestrates version checks, directory guards and ordered compilation of the bootloader and the kernel binaries. 
The following commands are available:

```sh
make [all]     # build bootloader and kernel binaries
make boson     # build bootloader binary, .build/boson/boson.efi
make muon      # build kernel binary, .build/muon/muon.elf
make image     # create .build/fat.img then copy bootloader and kernel binaries
make run       # create the image and run it in QEMU with OVMF
make debug     # create and run the image, opening GDB for debugging
```
> [!NOTE]
> The emulation (e.g. running `make run`) always uses KVM by default. Run the command with `KVM=0` to disable it and use QEMU's TCG instead. 

To clear the build directory and rebuild all artifacts from scratch, run:
```sh
make clear
```

#### Compilation Options
It is possible to alter certain behavior and optional features at compilation.
Either directly using the `c3c build` command or the Makefile shortcuts, the following flags are available.
C3 feature flags are specified with `-D <feature>`.
Refer to the table below the example for the complete list of options.

```sh
make run LOG_LEVEL=TRACE         # run with TRACE logs (and up) enabled
c3c build muon-x64 -D LOG_TRACE  # build with same options as above

make run LOG_LEVEL=DEBUG ANSI_COLORS=NO # run with DEBUG logs enabled and no ANSI-colored output
c3c build muon-x64 -D LOG_DEBUG -D ANSI_COLORS_NO # build with same options as above
```

| Feature | C3 Flag | Make Option |
| ------- | ------- | ----------- |
| **Finer Logs**<br> Enable finer level of logging. Option `level` can be `TRACE`, `DEBUG` or `INFO` (default). | `LOG_<level>` | `LOG_LEVEL=<level>` |
| **ANSI-colored Logs**<br> Enable or disable coloring of logs using standard ANSI codes. Enabled by default. Disable via flag. | `ANSI_COLORS_<YES\|NO>` | `ANSI_COLORS=<YES\|NO>` |

## Project Structure
| Path | Contents |
| ---- | -------- |
| `boot/` | Boot adapters for supported bootloaders and sources |
| `kernel/` | Architecture-agnostic kernel sources |
| `kernel/arch/` | Architecture-dependent kernel sources |
| `libs/std/` | Freestanding subset mirroring C3's `std` hierarchy (`_nolibc`, `core`, `collections`, `io`, `math`, `time`) |
| `libs/klib/` | Reusable freestanding libraries outside C3's official `std` (atomics/spinlocks, buddy allocator, formatting, LEB128) |
| `test/` | Kernel and library integration tests (`test/kernel/`, `test/std/`, `test/klib/`) |
| `scripts/` | Build and linker scripts |
| `.build/` | Build-time folder containing binaries and FAT image |

## Development
> [!WARNING]
> Muon is currently under active development and, as such, its interfaces and features may change or be removed without notice. It is **NOT** intended for daily use and probably won't be for a *very* long time.

Build settings are defined in the [`project.json`](project.json) configuration file.
The [`Makefile`](Makefile) provides targets for creating individual binaries, the image and running or debugging it in QEMU.
The default OVMF path is `/usr/share/ovmf/OVMF.fd`.

## Why C3?
The choice of [C3](https://c3-lang.org/) over more established and widely used languages, stems from a personal desire to try something new that is, at the same time, modern and effective.
C3 is a C evolution aiming to be safer, more powerful and ergonomic while keeping the familiarity and hardware control of C. 
It provides several useful additions for kernel programming, such as granular bitstructs, methods, semantic macros and zero-overhead error checks, all while being fully compatible with the C ABI.

Some of the most notable differences with C are: 
- the **absence of header files**, since now all of the source code is logically grouped in modules; to keep source code tidy, module interface and implementation are split in `*.c3i` and `*.c3` files respectively
- an **improved types system** allowing the definition of new, distinct types, structures and enums with associated values, along C-style type aliases and constant enums; it also allows compile-time and runtime **type reflection**
- new **semantic macros** that enable powerful meta-programming tricks like [defining a list of lambda functions for IRQs](/kernel/arch/x86_64/interrupts/routines.c3#L98:L109) at compile time
