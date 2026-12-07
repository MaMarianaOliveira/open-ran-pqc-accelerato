module jtag_interface (
    output wire tck,
    output wire tdi,
    input  wire tdo,
    output wire [31:0] ir_out,
    output wire virtual_state_sdr,
    output wire virtual_state_udr
);

    // Este módulo utiliza o IP interno da Intel (SLD_VIRTUAL_JTAG)
    sld_virtual_jtag #(
        .sld_ir_width(32)
    ) v_jtag (
        .tck(tck),
        .tdi(tdi),
        .tdo(tdo),
        .ir_out(ir_out),
        .virtual_state_sdr(virtual_state_sdr),
        .virtual_state_udr(virtual_state_udr)
    );

endmodule