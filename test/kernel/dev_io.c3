module muon::test @test;

import muon::dev::port;
import muon::dev::mmio;
import muon::dev::serial;

fn void dev_mmio_operations() {
    ulong[8] buffer = {};
    MemIO mmio = (MemIO)&buffer;

    mmio.write8(0, (char)0x42);
    test::@expect(mmio.read8(0) == (char)0x42);

    mmio.write16(2, (ushort)0x1234);
    test::@expect(mmio.read16(2) == (ushort)0x1234);

    mmio.write32(4, 0xDEADBEEF);
    test::@expect(mmio.read32(4) == 0xDEADBEEF);

    mmio.write64(8, 0x0123456789ABCDEF);
    test::@expect(mmio.read64(8) == 0x0123456789ABCDEF);
}

fn void dev_serial_port() {
    Serial* com1 = serial::of(SerialPort.COM1);
    test::@expect(com1 != null);
    test::@expect(com1.can_write());

    // Write a test character to COM1
    com1.put('.');
}

fn void dev_port_type() {
    Port p = 0x80;
    test::@expect(p == 0x80);
}
