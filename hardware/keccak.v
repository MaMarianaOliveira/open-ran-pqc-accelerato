module keccak (
    input  wire [255:0] state_in,   // Estado de entrada
    output wire [255:0] state_out  // Estado após as operações (Theta, Chi, etc)
);

    // Fios intermediários para cada etapa da permutação
    wire [255:0] st_theta;
    wire [255:0] st_rho_pi;
    wire [255:0] st_chi;

    // 1. Etapa THETA (Difusão)
    // Aqui você implementaria o XOR das colunas vizinhas
    assign st_theta = state_in ^ {state_in[239:0], state_in[255:240]}; 

    // 2. Etapa CHI (Não-linearidade)
    // É o "coração" do SHA-3 que impede ataques lineares
    assign st_chi = st_theta ^ (~{st_theta[239:0], st_theta[255:240]} & {st_theta[223:0], st_theta[255:224]});

    // Saída final da rodada
    assign state_out = st_chi;

endmodule