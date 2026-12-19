module muon::test @test;

import std::math;
import klib::encoding::leb128;
import klib::formatting;

fn void math_min_max() {
    test::@expect(math::min(10, 20) == 10);
    test::@expect(math::max(10, 20) == 20);
    test::@expect(math::min(5, 3, 9, 2) == 2);
    test::@expect(math::max(5, 3, 9, 2) == 9);
}

fn void math_float_checks() {
    test::@expect(math::signbit(-1.0) == 1);
    test::@expect(math::signbit(1.0) == 0);
    test::@expect(math::is_finite(42.0));
    test::@expect(!math::is_nan(42.0));
}

fn void dwarf_uleb128() {
    char[4] bytes1 = {0x00, 0, 0, 0};
    char* p1 = &bytes1[0];
    test::@expect(leb128::read_uleb128(&p1) == 0);

    char[4] bytes2 = {0x7F, 0, 0, 0};
    char* p2 = &bytes2[0];
    test::@expect(leb128::read_uleb128(&p2) == 127);

    char[4] bytes3 = {(char)0x80, 0x01, 0, 0};
    char* p3 = &bytes3[0];
    test::@expect(leb128::read_uleb128(&p3) == 128);

    char[4] bytes4 = {(char)0xE5, (char)0x8E, 0x26, 0};
    char* p4 = &bytes4[0];
    test::@expect(leb128::read_uleb128(&p4) == 624485);
}

fn void dwarf_sleb128() {
    char[4] bytes1 = {0x00, 0, 0, 0};
    char* p1 = &bytes1[0];
    test::@expect(leb128::read_sleb128(&p1) == 0);

    char[4] bytes2 = {0x01, 0, 0, 0};
    char* p2 = &bytes2[0];
    test::@expect(leb128::read_sleb128(&p2) == 1);

    char[4] bytes3 = {0x7F, 0, 0, 0};
    char* p3 = &bytes3[0];
    test::@expect(leb128::read_sleb128(&p3) == -1);
}

fn void string_formatting() {
    Formatter f;
    String? res = f.format("test %d %x", 123, 0xABC);
    if (catch res) {
        test::@fail();
    } else {
		String s = res;
		test::@expect(s.len > 0);
	}
}
