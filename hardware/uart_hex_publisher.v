module uart_hex_publisher (
    input  wire         clk,
    input  wire         start,
    input  wire [255:0] data_in,
    output reg          tx_pin
);

    localparam CLOCKS_PER_BIT = 1041;

    reg [31:0] clock_count = 32'd0;
    reg [3:0]  bit_index   = 4'd0;
    reg [4:0]  byte_index  = 5'd0; 
    reg [7:0]  current_byte = 8'd0;
    
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;
    reg [1:0] state = IDLE;

    initial tx_pin = 1'b1;

    always @(posedge clk) begin
        case (state)
            IDLE: begin
                tx_pin <= 1'b1;
                clock_count <= 32'd0;
                bit_index <= 4'd0;
                if (start) begin
                    byte_index <= 5'd31; // Começa do byte 31
                    state <= START;
                end
            end

            START: begin
                tx_pin <= 1'b0;
                current_byte <= data_in[(byte_index*8) +: 8];
                if (clock_count < CLOCKS_PER_BIT - 1) begin
                    clock_count <= clock_count + 1;
                end else begin
                    clock_count <= 32'd0;
                    state <= DATA;
                end
            end

            DATA: begin
                tx_pin <= current_byte[bit_index];
                if (clock_count < CLOCKS_PER_BIT - 1) begin
                    clock_count <= clock_count + 1;
                end else begin
                    clock_count <= 32'd0;
                    if (bit_index < 4'd7) begin
                        bit_index <= bit_index + 4'd1;
                    end else begin
                        bit_index <= 4'd0;
                        state <= STOP;
                    end
                end
            end

            STOP: begin
                tx_pin <= 1'b1;
                if (clock_count < CLOCKS_PER_BIT - 1) begin
                    clock_count <= clock_count + 1;
                end else begin
                    clock_count <= 32'd0;
                    if (byte_index > 5'd0) begin
                        byte_index <= byte_index - 5'd1;
                        state <= START;
                    end else begin
                        state <= IDLE;
                    end
                end
            end
        endcase
    end
endmodule