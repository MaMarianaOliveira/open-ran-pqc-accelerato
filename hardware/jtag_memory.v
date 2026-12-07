module jtag_memory #(
    parameter REGISTER_WIDTH = 32,
    parameter REGISTER_COUNT = 16
)(
    input  wire clk,
    output wire [(REGISTER_WIDTH * REGISTER_COUNT) - 1 : 0] out_regs,
    input  wire [(REGISTER_WIDTH * REGISTER_COUNT) - 1 : 0] in_regs
);

    wire [31:0] ir_out; 
    wire tck, tdi, tdo, sdr, udr;

    // Conexão com a interface JTAG física
    jtag_interface jtag_phy (
        .tck(tck),
        .tdi(tdi),
        .tdo(tdo),
        .ir_out(ir_out),
        .virtual_state_sdr(sdr),
        .virtual_state_udr(udr)
    );

    reg [REGISTER_WIDTH*REGISTER_COUNT-1:0] registers_out;
    assign out_regs = registers_out;

    // Lógica de deslocamento de bits (Shift) corrigida
    always @(posedge tck) begin
        if (sdr) begin
            if (ir_out < REGISTER_COUNT) begin
                // O operador +: permite usar ir_out como base, 
                // desde que a largura (REGISTER_WIDTH) seja constante.
                registers_out[ir_out * REGISTER_WIDTH +: REGISTER_WIDTH] <= 
                {tdi, registers_out[(ir_out * REGISTER_WIDTH + 1) +: (REGISTER_WIDTH - 1)]};
            end
        end
    end

    // Seleciona o bit de saída baseado no registrador atual
    assign tdo = (ir_out < REGISTER_COUNT) ? in_regs[ir_out * REGISTER_WIDTH] : 1'b0;

endmodule