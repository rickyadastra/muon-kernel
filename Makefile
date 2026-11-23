BUILD_DIR 		:= ./.build
FATIMG			:= fat.img
FATIMG_TESTS 	:= fat-tests.img

BOSON_BUILDDIR	:= $(BUILD_DIR)/boson
BOSON_TARGET 	:= $(BUILD_DIR)/boson/boson.efi

# Muon specific feature flags, see README.md
LOG_LEVEL		:= INFO 	# INFO (default), DEBUG, TRACE
ANSI_COLORS		:= YES		# YES (default), NO

MUON_BUILDDIR	:= $(BUILD_DIR)/muon
MUON_TARGET 	:= $(BUILD_DIR)/muon/muon.elf
MUON_TESTS	 	:= $(BUILD_DIR)/muon/muon-test.elf
MUON_FLAGS		:= --build-dir $(MUON_BUILDDIR) \
				   --output-dir $(MUON_BUILDDIR) \
				   -D BOOT_BOSON \
				   -D LOG_$(LOG_LEVEL) \
				   -D ANSI_COLORS_$(ANSI_COLORS)

C3C				:= c3c
C3C_FLAGS		:= --trust=full \
				   --warn-builtin=no \
				   --exec-dir $(MUON_BUILDDIR)
C3C_MIN_VER		:= 0.8.4
C3C_VERSION		:= $(shell $(C3C) --version | awk '/C3 Compiler Version/ {print $$4}')

# dinamically control kvm emulation - use KVM=0 to use QEMU's TCG instead
KVM				?= 1

ifeq ($(KVM), 1)
	QEMU_CPU_FLAGS := -cpu host -enable-kvm
else
	QEMU_CPU_FLAGS := -cpu qemu64,+popcnt,+tsc,+rdrand
endif

QEMU			:= qemu-system-x86_64
QEMU_FLAGS		:= -bios /usr/share/ovmf/OVMF.fd \
				   $(QEMU_CPU_FLAGS) -net none -m 1G \
				   -chardev pty,id=COM2 -serial chardev:COM2 \
				   -chardev pty,id=COM3 -serial chardev:COM3
QEMU_RUN		:= -serial stdio
QEMU_DEBUG 		:= -serial file:serial.log -s -S -d cpu_reset,int \
				   -D qemu.log
QEMU_TESTS		:= -nographic -no-reboot \
				   -device isa-debug-exit,iobase=0xf4,iosize=0x04 \

GDB				= gdb
GDB_FLAGS 		= -ex "target remote localhost:1234" \
				  -ex "layout split" \
				  -ex "set scheduler-locking step" \
				  -ex "set disassembly-flavor att" \
				  -ex "focus cmd" \
				  -ex "set confirm off" \
				  -ex "symbol-file ${MUON_TARGET}" \
				  -ex "hbr arch.panic"

MAKEFLAGS += --no-print-directory

.PHONY: $(BOSON_TARGET) $(MUON_TARGET) $(MUON_TESTS) $(FATIMG) all run debug

all: boson muon
boson: $(BOSON_TARGET)
muon: $(MUON_TARGET)

$(FATIMG): $(BUILD_DIR)/$(FATIMG)

$(BOSON_TARGET): check-ver | $(BUILD_DIR)
	@echo "[Make] Building boson bootloader"
	@$(MAKE) -C boot/boson BUILD_DIR=../../$(BOSON_BUILDDIR)

$(MUON_TARGET): check-ver | $(BUILD_DIR)
	@echo "[Make] Building muon kernel"
	@$(C3C) build muon-x64 $(C3C_FLAGS) $(MUON_FLAGS)
	@$(C3C) run muon-x64-symbols $(C3C_FLAGS)

$(MUON_TESTS): check-ver | $(BUILD_DIR)
	@echo "[Make] Preparing muon kernel tests"
	@$(C3C) build muon-x64-tests $(C3C_FLAGS) $(MUON_FLAGS) --testing -D TEST_ENABLED
	@$(C3C) run muon-x64-symbols $(C3C_FLAGS) 

clear:
	@rm -rf $(BUILD_DIR)
	@echo "[Make] Cleared build files"

$(BUILD_DIR)/$(FATIMG): $(MUON_TARGET) boson
$(BUILD_DIR)/$(FATIMG_TESTS): $(MUON_TESTS) boson

$(BUILD_DIR)/$(FATIMG) $(BUILD_DIR)/$(FATIMG_TESTS):
	@dd if=/dev/zero of=$@ bs=1k count=1440
	@mformat -i $@ -f 1440 ::
	@mmd -i $@ ::/EFI
	@mmd -i $@ ::/EFI/BOOT
	@mmd -i $@ ::/EFI/BOOT/modules
	@mcopy -i $@ $(BOSON_TARGET) ::/EFI/BOOT/BOOTX64.EFI
	@mcopy -i $@ $< ::/EFI/BOOT/muon.sys
	@mcopy -i $@ $(dir $<)muon.sym ::/EFI/BOOT/modules/muon.sym

run: $(BUILD_DIR)/$(FATIMG)
	$(QEMU) $(QEMU_RUN) $(QEMU_FLAGS) -drive file=$<,format=raw

debug: $(BUILD_DIR)/$(FATIMG)
	@$(QEMU) $(QEMU_DEBUG) $(QEMU_FLAGS) -drive file=$<,format=raw &
	@$(GDB) $(GDB_FLAGS)

run-tests: $(BUILD_DIR)/$(FATIMG_TESTS)
	$(QEMU) $(QEMU_TESTS) $(QEMU_FLAGS) -drive file=$<,format=raw

$(BUILD_DIR):
	@mkdir -p $@

check-ver:
	@RES=$$( { echo "$(C3C_VERSION)"; echo "$(C3C_MIN_VER)"; } | sort -V | head -n1 ); \
	if [ "$$RES" != "$(C3C_MIN_VER)" ]; then \
		echo "\nCurrent C3 Compiler version is $(C3C_VERSION), but at least version $(C3C_MIN_VER) is required.\nPlease update c3c (https://c3-lang.org/getting-started/prebuilt-binaries/) and retry.\n"; \
		exit 1; \
	fi \
