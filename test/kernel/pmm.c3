module muon::test @test;

import muon::mem::pmm;

fn void pmm_single_frame_lifecycle() {
    pmm::PhysAddr? maybeAddr = pmm::alloc(1);
    if (catch maybeAddr) {
        test::@fail();
    } else {
		pmm::PhysAddr addr = maybeAddr;
		test::@expect(addr != 0);
		test::@expect(addr % pmm::FRAME_SIZE == 0);

		usz frameId = pmm::@frame_of(addr);
		pmm::FrameState? maybeSt = pmm::get(frameId);
		if (catch maybeSt) {
			test::@fail();
		} else {
			test::@expect(maybeSt == pmm::FrameState.USED);
		}

		if (catch pmm::free(addr, 1)) {
			test::@fail();
		}

		pmm::FrameState? maybeFreedSt = pmm::get(frameId);
		if (catch maybeFreedSt) {
			test::@fail();
		} else {
			test::@expect(maybeFreedSt == pmm::FrameState.FREE);
		}
	}
}

fn void pmm_multiple_frames() {
    pmm::PhysAddr? maybeAddr = pmm::alloc(4);
    if (catch maybeAddr) {
        test::@fail();
    } else {
		pmm::PhysAddr addr = maybeAddr;
		test::@expect(addr != 0);
		test::@expect(addr % pmm::FRAME_SIZE == 0);

		usz baseFrame = pmm::@frame_of(addr);
		for (usz i = 0; i < 4; i++) {
			pmm::FrameState? st = pmm::get(baseFrame + i);
			if (catch st) {
				test::@fail();
			} else {
				test::@expect(st == pmm::FrameState.USED);
			} 
		}

		if (catch pmm::free(addr, 4)) {
			test::@fail();
		}

		for (usz i = 0; i < 4; i++) {
			pmm::FrameState? st = pmm::get(baseFrame + i);
			if (catch st) {
				test::@fail();
			} else {
				test::@expect(st == pmm::FrameState.FREE);
			}
		}
	}
}
