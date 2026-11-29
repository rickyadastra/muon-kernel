module muon::test @test;

import arch::mem;

fn void heap_alloc_and_free() {
    void* ptr = mem::alloc(64);
    test::@expect(ptr != null);

    char* bytes = (char*)ptr;
    for (usz i = 0; i < 64; i++) {
        bytes[i] = (char)(i & 0x7F);
    }
    for (usz i = 0; i < 64; i++) {
        test::@expect(bytes[i] == (char)(i & 0x7F));
    }

    mem::free(ptr);
}

fn void heap_multiple_allocations() {
    void* p1 = mem::alloc(16);
    void* p2 = mem::alloc(128);
    void* p3 = mem::alloc(512);

    test::@expect(p1 != null);
    test::@expect(p2 != null);
    test::@expect(p3 != null);

    test::@expect(p1 != p2);
    test::@expect(p2 != p3);
    test::@expect(p1 != p3);

    mem::free(p1);
    mem::free(p2);
    mem::free(p3);
}

fn void heap_alloc_pages() {
    uptr? maybePages = mem::alloc_pages(2, clear: true);
    if (catch maybePages) {
        test::@fail();
    } else {
		uptr pages = maybePages;
		test::@expect(pages != 0);

		char* p = (char*)pages;
		test::@expect(p[0] == 0);
		test::@expect(p[4096] == 0);

		if (catch mem::free_pages(pages, 2)) {
			test::@fail();
		}
	}
}
