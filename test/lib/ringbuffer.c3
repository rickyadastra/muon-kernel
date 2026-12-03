module muon::test @test;

import std::io::ringbuffer;
import std::io::stream;

fn void ringbuffer_empty_and_full() {
    RingBuffer{4} rb;
    test::@expect(rb.is_empty());
    test::@expect(!rb.is_full());
    test::@expect(rb.available() == 4);

    if (catch rb.put('A')) { test::@fail(); }
    if (catch rb.put('B')) { test::@fail(); }
    if (catch rb.put('C')) { test::@fail(); }
    if (catch rb.put('D')) { test::@fail(); }

    test::@expect(!rb.is_empty());
    test::@expect(rb.is_full());
    test::@expect(rb.available() == 0);

    // Overflow check
    if (catch err = rb.put('E')) {
        test::@expect(err == stream::FULL);
    } else {
        test::@fail();
    }
}

fn void ringbuffer_peek_and_get() {
    RingBuffer{4} rb;
    if (catch rb.put('x')) { test::@fail(); }
    if (catch rb.put('y')) { test::@fail(); }

    test::@expect((rb.peek() ?? ' ') == 'x');
    test::@expect((rb.peek() ?? ' ') == 'x');
    test::@expect(rb.count == 2);

    char c1 = rb.get() ?? ' ';
    test::@expect(c1 == 'x');
    char c2 = rb.get() ?? ' ';
    test::@expect(c2 == 'y');
    test::@expect(rb.is_empty());

    // Underflow check
    if (catch err = rb.get()) {
        test::@expect(err == stream::EMPTY);
    } else {
        test::@fail();
    }
}

fn void ringbuffer_wraparound() {
    RingBuffer{4} rb;

    if (catch rb.put('1')) { test::@fail(); }
    if (catch rb.put('2')) { test::@fail(); }
    if (catch rb.put('3')) { test::@fail(); }

    test::@expect((rb.get() ?? ' ') == '1');
    test::@expect((rb.get() ?? ' ') == '2');

    // Head wraps around
    if (catch rb.put('4')) { test::@fail(); }
    if (catch rb.put('5')) { test::@fail(); }

    test::@expect(rb.count == 3);
    test::@expect((rb.get() ?? ' ') == '3');
    test::@expect((rb.get() ?? ' ') == '4');
    test::@expect((rb.get() ?? ' ') == '5');
    test::@expect(rb.is_empty());
}

fn void ringbuffer_flush() {
    RingBuffer{8} rb;
    if (catch rb.put('a')) { test::@fail(); }
    if (catch rb.put('b')) { test::@fail(); }
    if (catch rb.put('c')) { test::@fail(); }

    test::@expect(rb.count == 3);
    usz flushed = rb.flush();
    test::@expect(flushed == 3);
    test::@expect(rb.is_empty());
    test::@expect(rb.available() == 8);
}
