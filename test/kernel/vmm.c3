module muon::test @test;

import muon::mem::vmm;
import arch::mem::paging;
import muon::mem::pmm;

fn void vmm_address_align() {
    test::@expect(vmm::@align_addr(0x1000, 0x1000) == 0x1000);
    test::@expect(vmm::@align_addr(0x1001, 0x1000) == 0x1000);
    test::@expect(vmm::@align_addr(0x1fff, 0x1000) == 0x1000);
    test::@expect(vmm::@align_addr(0x2000, 0x1000) == 0x2000);
}

fn void vmm_page_calculations() {
    test::@expect(vmm::@pages(0, 0x1000) == 0);
    test::@expect(vmm::@pages(1, 0x1000) == 1);
    test::@expect(vmm::@pages(4096, 0x1000) == 1);
    test::@expect(vmm::@pages(4097, 0x1000) == 2);
    test::@expect(vmm::@pages(8192, 0x1000) == 2);
}

fn void vmm_table_entry_bitfield() {
    TableEntry entry = {};
    test::@expect(!entry.present);
    test::@expect(!entry.readWrite);
    test::@expect(!entry.userPage);
    test::@expect(!entry.huge);

    entry.present = true;
    entry.readWrite = true;
    entry.userPage = false;
    entry.addr = 0x12345;

    test::@expect(entry.present);
    test::@expect(entry.readWrite);
    test::@expect(!entry.userPage);
    test::@expect(entry.addr == 0x12345);
}

fn void vmm_physmap_access() {
    pmm::PhysAddr? maybeFrame = pmm::alloc(1);
    if (catch maybeFrame) {
        test::@fail();
    } else {
		pmm::PhysAddr frame = maybeFrame;
		defer (void)pmm::free(frame, 1);
		// Access frame through direct physical map
		uptr virtAddr = vmm::@phys((uptr)frame);
		test::@expect(virtAddr != 0);

		char* ptr = (char*)virtAddr;
		ptr[0] = (char)0xAA;
		ptr[4095] = (char)0x55;

		test::@expect(ptr[0] == (char)0xAA);
		test::@expect(ptr[4095] == (char)0x55);

		// Clean up memory
		ptr[0] = 0;
		ptr[4095] = 0;
	}
}
