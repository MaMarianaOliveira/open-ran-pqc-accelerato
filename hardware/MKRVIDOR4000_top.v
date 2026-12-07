module MKRVIDOR4000_top (
    input  wire wCLK_10M,      
    output wire [2:0] wLED,    
    output wire FPGA_TX        
);

    wire [255:0] dados_da_cpu;
    wire [255:0] hash_do_fpga;
    reg  [255:0] dados_antigos;
    reg          trigger_uart;

    // 1. Instância JTAG (Mantemos exatamente como o seu original)
    jtag_memory #(
        .REGISTER_WIDTH(32),
        .REGISTER_COUNT(16)
    ) jtag_inst (
        .clk(wCLK_10M),
        .out_regs({dados_da_cpu}), 
        .in_regs({hash_do_fpga})   
    );

    // 2. O SEU Keccak (Voltou a ser como era, sem clk ou done)
    keccak seu_acelerador (
        .state_in(dados_da_cpu),
        .state_out(hash_do_fpga)
    );

    // 3. Lógica de Gatilho: Dispara a UART quando os dados mudarem
    always @(posedge wCLK_10M) begin
        dados_antigos <= dados_da_cpu;
        if (dados_da_cpu != dados_antigos) 
            trigger_uart <= 1'b1;
        else 
            trigger_uart <= 1'b0;
    end

    // 4. Módulo de Transmissão Serial
    uart_hex_publisher serial_out (
        .clk(wCLK_10M),
        .start(trigger_uart),   
        .data_in(hash_do_fpga), 
        .tx_pin(FPGA_TX)        
    );

    assign wLED = 3'b111;

endmodule