##! Tripwire: alert on any Modbus request from a source that is not the known controller. In the lab baseline the only legitimate Modbus master is 10.149.245.179 (OpenPLC).

module Tripwire;

# Controllers allowed to speak Modbus. Update when the hotspot reassigns addresses.
const allowed_sources: set[addr] = {
    10.149.245.179,
} &redef;

event modbus_message(c: connection, headers: ModbusHeaders, is_orig: bool)
    {
    # Requests only. Responses come from the device, not a master.
    if ( ! is_orig )
        return;

    if ( c$id$orig_h !in allowed_sources )
        print fmt("[TRIPWIRE] unauthorised Modbus request from %s", c$id$orig_h);
    }

# Sane range for the speed setpoint (holding register 0).
const max_speed: count = 100;

event modbus_write_single_register_request(c: connection, headers: ModbusHeaders,
                                           address: count, value: count)
    {
    if ( value > max_speed )
        print fmt("[TRIPWIRE] out-of-range register write: addr %d value %d from %s",
                  address, value, c$id$orig_h);
    }