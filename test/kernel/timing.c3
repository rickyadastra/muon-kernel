module muon::test @test;

import muon::dev::timing;
import muon::dev::timing::hpet;

fn void timing_ticks_and_uptime() {
    ulong t1 = timing::get_ticks();
    ulong t2 = timing::get_ticks();
    test::@expect(t2 >= t1);

    ulong uptime1 = timing::get_uptime_us();
    ulong uptime2 = timing::get_uptime_us();
    test::@expect(uptime2 >= uptime1);
}

fn void timing_hpet_counter() {
    ulong c1 = hpet::get_counter();
    ulong c2 = hpet::get_counter();
    test::@expect(c2 >= c1);
}

fn void timing_event_cancellation() {
    TimerEvent ev = {
        .timestamp = 9999999999,
        .callback = null,
        .context = null,
        .isCancelled = false
    };

    test::@expect(!ev.isCancelled);
    ev.cancel();
    test::@expect(ev.isCancelled);
}
