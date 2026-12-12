module Firewall_code (
    input  wire        clk,
    input  wire        rst,
    input  wire        packet_valid,
    input  wire [31:0] src_ip,
    input  wire [31:0] dst_ip,
    input  wire [7:0]  protocol,
    input  wire [15:0] src_port,
    input  wire [15:0] dst_port,

    output reg         decision_valid,
    output reg         packet_allow,
    output reg         alarm,
    output reg [31:0]  allowed_count,
    output reg [31:0]  dropped_count
);

    localparam [31:0] SERVER_IP = 32'hC0A8010A;
    localparam [31:0] TCP_CLIENT = 32'hC0A80114;
    localparam [31:0] UDP_CLIENT = 32'hC0A8011E;

    localparam [7:0] TCP_PROTOCOL = 8'd6;
    localparam [7:0] UDP_PROTOCOL = 8'd17;

    localparam [15:0] TCP_PORT = 16'd502;
    localparam [15:0] UDP_PORT = 16'd123;

    reg allow_comb;

    // Combinational firewall rule matching
    always @(*) begin
        allow_comb = 1'b0;

        if ((src_ip == TCP_CLIENT) &&
            (dst_ip == SERVER_IP) &&
            (protocol == TCP_PROTOCOL) &&
            (dst_port == TCP_PORT)) begin

            allow_comb = 1'b1;

        end
        else if ((src_ip == UDP_CLIENT) &&
                 (dst_ip == SERVER_IP) &&
                 (protocol == UDP_PROTOCOL) &&
                 (dst_port == UDP_PORT)) begin

            allow_comb = 1'b1;

        end
    end

    // Sequential decision and counters
    always @(posedge clk) begin
        if (rst) begin
            decision_valid <= 1'b0;
            packet_allow   <= 1'b0;
            alarm          <= 1'b0;
            allowed_count  <= 32'd0;
            dropped_count  <= 32'd0;
        end
        else begin
            decision_valid <= packet_valid;

            if (packet_valid) begin
                packet_allow <= allow_comb;

                if (allow_comb) begin
                    allowed_count <= allowed_count + 1'b1;
                    alarm <= 1'b0;
                end
                else begin
                    dropped_count <= dropped_count + 1'b1;
                    alarm <= 1'b1;
                end
            end
            else begin
                packet_allow <= 1'b0;
                alarm <= 1'b0;
            end
        end
    end

endmodule