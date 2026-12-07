`timescale 1ns/1ps

module tb_keccak();
    // 1. Sinais que vão se conectar ao seu módulo
    reg  [255:0] sinal_entrada;
    wire [255:0] sinal_saida;

    // 2. Instancia o seu Keccak (conecta os fios)
    keccak dut (
        .state_in(sinal_entrada),
        .state_out(sinal_saida)
    );

    // 3. O "Roteiro" da simulação
    initial begin
        // Primeiro teste: Tudo zero
        sinal_entrada = 256'h0;
        #20; // Espera 20 nanosegundos
        
        // Segundo teste: Um valor em hexadecimal (PQC Test)
        sinal_entrada = 256'hABCDEF1234567890ABCDEF1234567890ABCDEF1234567890ABCDEF1234567890;
        #20;

        // Terceiro teste: Inverter os bits
        sinal_entrada = ~sinal_entrada;
        #20;

        $display("Simulação concluída, Mariana!");
        $stop; // Pausa a simulação para você olhar as ondas
    end
endmodule