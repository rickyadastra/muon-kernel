module muon::test @test;

import std::time::datetime;

fn void datetime_leap_year_rules() {
    test::@expect(datetime::@is_leap_year(2000));
    test::@expect(datetime::@is_leap_year(2024));
    test::@expect(!datetime::@is_leap_year(1900));
    test::@expect(!datetime::@is_leap_year(2023));
    test::@expect(!datetime::@is_leap_year(2100));
}

fn void datetime_construction() {
    Datetime dt = datetime::to_datetime(2026, 11, 23, 20, 30, 15);
    test::@expect(dt.year == 2026);
    test::@expect(dt.month == 11);
    test::@expect(dt.day == 23);
    test::@expect(dt.hour == 20);
    test::@expect(dt.minute == 30);
    test::@expect(dt.second == 15);
}

fn void datetime_epoch_roundtrip() {
    Datetime epochDt = datetime::epoch_to_datetime(0);
    test::@expect(epochDt.year == 1970);
    test::@expect(epochDt.month == 1);
    test::@expect(epochDt.day == 1);
    test::@expect(epochDt.hour == 0);
    test::@expect(epochDt.minute == 0);
    test::@expect(epochDt.second == 0);

    ulong secs = epochDt.seconds_since_epoch() ?? 999999;
    test::@expect(secs == 0);

    Datetime dt1700 = datetime::epoch_to_datetime(1700000000);
    test::@expect(dt1700.year == 2023);
    test::@expect(dt1700.month == 11);
    test::@expect(dt1700.day == 14);
    test::@expect(dt1700.hour == 22);
    test::@expect(dt1700.minute == 13);
    test::@expect(dt1700.second == 20);

    ulong secsRoundtrip = dt1700.seconds_since_epoch() ?? 999999;
    test::@expect(secsRoundtrip == 1700000000);
}

fn void datetime_weekday_calculation() {
    Datetime dtEpoch = datetime::to_datetime(1970, 1, 1, 0, 0, 0);
    test::@expect(dtEpoch.weekday() == Weekday.THURSDAY);

    Datetime dt2000 = datetime::to_datetime(2000, 1, 1, 0, 0, 0);
    test::@expect(dt2000.weekday() == Weekday.SATURDAY);
}
