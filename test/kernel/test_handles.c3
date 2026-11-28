module muon::test @test;

import muon::authority;
import muon::authority::handle;
import muon::authority::table;
import muon::authority::object;
import std::atomic;

struct DummyKernelObject (KernelObject) {
    RefCount refcount;
}

fn void DummyKernelObject.track_ref(&self) @dynamic => self.refcount.increment();
fn void DummyKernelObject.drop_ref(&self) @dynamic => self.refcount.decrement();
fn usz DummyKernelObject.get_ref_count(&self) @dynamic => self.refcount.load();

fn void handle_bitfields() {
    Handle h = handle::make(0x1234, 0x5678, 0xABCD);
    test::@expect(h.index == 0x1234);
    test::@expect(h.generation == 0x5678);
    test::@expect(h.salt == 0xABCD);
}

fn void handle_table_lifecycle() {
    DummyKernelObject obj;
    obj.refcount.store(1);

    ObjectTable tbl;
    if (catch tbl.init(64)) {
        test::@fail();
    }
    defer {
        if (catch tbl.destroy()) {
            test::@fail();
        }
    }

    Handle? maybeH = tbl.insert(&obj, (ObjectRights)0x7);
    if (catch maybeH) {
        test::@fail();
    } else {
		Handle h = maybeH;
		test::@expect(h.index < 64);

		ObjectSlot* slot = tbl.get(h);
		test::@expect(slot.present());
		test::@expect(slot.rights == (ObjectRights)0x7);
		test::@expect(slot.object.ptr == (void*)&obj);

		KernelObject removedObj = tbl.remove(h);
		test::@expect(removedObj.ptr == (void*)&obj);
		test::@expect(!tbl.entries[h.index].present());
	}
}
