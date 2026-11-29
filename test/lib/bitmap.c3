module muon::test @test;

import std::collections;
import std::collections::bitmap;

fn void bitmap_init_and_properties() {
    ulong[2] raw = {0, 0};
    BitMap bm = bitmap::init(&raw, 128);

    test::@expect(bm.len() == 128);
    test::@expect(bm.cardinality() == 0);
    test::@expect(!bm.get_bool(0));
    test::@expect(!bm.get_bool(63));
    test::@expect(!bm.get_bool(64));
    test::@expect(!bm.get_bool(127));
}

fn void bitmap_set_and_clear() {
    ulong[2] raw = {0, 0};
    BitMap bm = bitmap::init(&raw, 128);

    bm.set(0);
    bm.set(63);
    bm.set(64);
    bm.set(127);

    test::@expect(bm.get_bool(0));
    test::@expect(bm.get_bool(63));
    test::@expect(bm.get_bool(64));
    test::@expect(bm.get_bool(127));

    test::@expect(!bm.get_bool(1));
    test::@expect(!bm.get_bool(62));
    test::@expect(!bm.get_bool(65));
    test::@expect(!bm.get_bool(126));

    test::@expect(bm.cardinality() == 4);

    bm.clear(63);
    test::@expect(!bm.get_bool(63));
    test::@expect(bm.cardinality() == 3);

    bm.clear(0);
    test::@expect(!bm.get_bool(0));
    test::@expect(bm.cardinality() == 2);

    bm.clear(64);
    bm.clear(127);
    test::@expect(bm.cardinality() == 0);
}

fn void bitmap_find_free() {
    ulong[2] raw = {0, 0};
    BitMap bm = bitmap::init(&raw, 128);

    usz idx0 = bm.find_free() ?? 999;
    test::@expect(idx0 == 0);
    bm.set(0);

    usz idx1 = bm.find_free() ?? 999;
    test::@expect(idx1 == 1);
    bm.set(1);

    usz idx2 = bm.find_free() ?? 999;
    test::@expect(idx2 == 2);
    bm.set(2);

    test::@expect(bm.cardinality() == 3);
}

fn void bitmap_full_condition() {
    ulong[2] raw = {ulong::max, ulong::max};
    BitMap bm = bitmap::init(&raw, 128);

    test::@expect(bm.cardinality() == 128);

    if (catch err = bm.find_free()) {
        test::@expect(err == collections::BITMAP_FULL);
    } else {
        test::@fail();
    }

    bm.clear(77);
    test::@expect(bm.cardinality() == 127);

    usz freed = bm.find_free() ?? 999;
    test::@expect(freed == 77);
}
