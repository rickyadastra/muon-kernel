module muon::test @test;

import std::collections;
import std::collections::linkedlist;
import arch::mem;

fn void linkedlist_empty_and_add() {
    LinkedList{int} list = linkedlist::init{int}(mem::get_allocator());
    test::@expect(list.is_empty());
    test::@expect(list.size == 0);

    list.add(42);
    test::@expect(!list.is_empty());
    test::@expect(list.size == 1);
    test::@expect((list.first() ?? 0) == 42);
    test::@expect((list.last() ?? 0) == 42);

    list.add(84);
    test::@expect(list.size == 2);
    test::@expect((list.first() ?? 0) == 42);
    test::@expect((list.last() ?? 0) == 84);

    // Teardown
    while (!list.is_empty()) {
        (void)list.remove_at(0);
    }
    test::@expect(list.is_empty());
    test::@expect(list.size == 0);
}

fn void linkedlist_insert_and_get() {
    LinkedList{int} list = linkedlist::init{int}(mem::get_allocator());

    list.add(10);
    list.add(30);

    // Insert between 10 and 30
    if (catch list.insert_at(1, 20)) {
        test::@fail();
    }
    test::@expect(list.size == 3);
    test::@expect((list.get(0) ?? -1) == 10);
    test::@expect((list.get(1) ?? -1) == 20);
    test::@expect((list.get(2) ?? -1) == 30);

    // Insert at head
    if (catch list.insert_at(0, 5)) {
        test::@fail();
    }
    test::@expect(list.size == 4);
    test::@expect((list.first() ?? -1) == 5);
    test::@expect((list.get(0) ?? -1) == 5);
    test::@expect((list.get(1) ?? -1) == 10);

    // Insert at tail
    if (catch list.insert_at(4, 40)) {
        test::@fail();
    }
    test::@expect(list.size == 5);
    test::@expect((list.last() ?? -1) == 40);
    test::@expect((list.get(4) ?? -1) == 40);

    // Teardown
    while (!list.is_empty()) {
        (void)list.remove_at(0);
    }
    test::@expect(list.is_empty());
}

fn void linkedlist_remove_at() {
    LinkedList{int} list = linkedlist::init{int}(mem::get_allocator());

    list.add(100);
    list.add(200);
    list.add(300);

    // Remove middle
    int valMid = list.remove_at(1) ?? -1;
    test::@expect(valMid == 200);
    test::@expect(list.size == 2);
    test::@expect((list.get(0) ?? -1) == 100);
    test::@expect((list.get(1) ?? -1) == 300);

    // Remove head
    int valHead = list.remove_at(0) ?? -1;
    test::@expect(valHead == 100);
    test::@expect(list.size == 1);
    test::@expect((list.first() ?? -1) == 300);

    // Remove last remaining
    int valTail = list.remove_at(0) ?? -1;
    test::@expect(valTail == 300);
    test::@expect(list.is_empty());
    test::@expect(list.size == 0);
}

fn void linkedlist_remove_by_value() {
    LinkedList{int} list = linkedlist::init{int}(mem::get_allocator());

    list.add(1);
    list.add(2);
    list.add(3);

    bool removed = list.remove(2);
    test::@expect(removed);
    test::@expect(list.size == 2);
    test::@expect((list.get(0) ?? -1) == 1);
    test::@expect((list.get(1) ?? -1) == 3);

    bool notFound = list.remove(99);
    test::@expect(!notFound);

    // Teardown
    while (!list.is_empty()) {
        (void)list.remove_at(0);
    }
    test::@expect(list.is_empty());
}

fn void linkedlist_bounds_checking() {
    LinkedList{int} list = linkedlist::init{int}(mem::get_allocator());

    if (catch err = list.get(0)) {
        test::@expect(err == collections::OUT_OF_BOUNDS);
    } else {
        test::@fail();
    }

    if (catch err = list.remove_at(0)) {
        test::@expect(err == collections::OUT_OF_BOUNDS);
    } else {
        test::@fail();
    }

    if (catch err = list.insert_at(1, 10)) {
        test::@expect(err == collections::OUT_OF_BOUNDS);
    } else {
        test::@fail();
    }
}
