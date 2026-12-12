module firewall_top (
    input  wire       clk,
    input  wire       btnCpuReset,
    output reg  [3:0] led
);

    // Active-low reset button.
    // Asynchronous assertion, synchronous release.
    reg [1:0] reset_sync;
    wire rst = reset_sync[1];

    always @(posedge clk or negedge btnCpuReset) begin
        if (!btnCpuReset)
            reset_sync <= 2'b11;
        else
            reset_sync <= {reset_sync[0], 1'b0};
    end

    // Firewall input signals
    reg [31:0] src_ip;
    reg [31:0] dst_ip;
    reg [7:0]  protocol;
    reg [15:0] src_port;
    reg [15:0] dst_port;
    reg packet_valid;

    // Firewall output signals
    wire decision_valid;
    wire packet_allow;
    wire alarm;

    wire [31:0] allowed_count;
    wire [31:0] dropped_count;

    // Firewall core instance
    // Make sure your core module is named firewall_core.
    Firewall_code uut (
        .clk(clk),
        .rst(rst),
        .packet_valid(packet_valid),
        .src_ip(src_ip),
        .dst_ip(dst_ip),
        .protocol(protocol),
        .src_port(src_port),
        .dst_port(dst_port),
        .decision_valid(decision_valid),
        .packet_allow(packet_allow),
        .alarm(alarm),
        .allowed_count(allowed_count),
        .dropped_count(dropped_count)
    );

    // 100 MHz clock: one packet every second
    reg [26:0] timer;
    reg [2:0] packet_index;

    // Packet generator and LED controller
    always @(posedge clk) begin
        if (rst) begin
            timer        <= 0;
            packet_index <= 0;
            packet_valid <= 0;

            src_ip       <= 0;
            dst_ip       <= 0;
            protocol     <= 0;
            src_port     <= 0;
            dst_port     <= 0;

            led          <= 4'b0000;
        end
        else begin
            packet_valid <= 1'b0;

            // Generate a packet every second
            if (timer == 27'd99999999) begin
                timer        <= 0;
                packet_valid <= 1'b1;

                case (packet_index)

                    // Test 1: Allowed TCP
                    3'd0: begin
                        src_ip   <= 32'hC0A80114;
                        dst_ip   <= 32'hC0A8010A;
                        protocol <= 8'd6;
                        src_port <= 16'd4000;
                        dst_port <= 16'd502;
                    end

                    // Test 2: Allowed UDP
                    3'd1: begin
                        src_ip   <= 32'hC0A8011E;
                        dst_ip   <= 32'hC0A8010A;
                        protocol <= 8'd17;
                        src_port <= 16'd5000;
                        dst_port <= 16'd123;
                    end

                    // Test 3: Invalid source IP
                    3'd2: begin
                        src_ip   <= 32'hC0A80155;
                        dst_ip   <= 32'hC0A8010A;
                        protocol <= 8'd6;
                        src_port <= 16'd4000;
                        dst_port <= 16'd502;
                    end

                    // Test 4: Invalid destination IP
                    3'd3: begin
                        src_ip   <= 32'hC0A80114;
                        dst_ip   <= 32'hC0A80199;
                        protocol <= 8'd6;
                        src_port <= 16'd4000;
                        dst_port <= 16'd502;
                    end

                    // Test 5: Invalid protocol
                    3'd4: begin
                        src_ip   <= 32'hC0A80114;
                        dst_ip   <= 32'hC0A8010A;
                        protocol <= 8'd1;
                        src_port <= 16'd4000;
                        dst_port <= 16'd502;
                    end

                    // Test 6: Invalid destination port
                    3'd5: begin
                        src_ip   <= 32'hC0A80114;
                        dst_ip   <= 32'hC0A8010A;
                        protocol <= 8'd6;
                        src_port <= 16'd4000;
                        dst_port <= 16'd80;
                    end

                    default: begin
                        src_ip   <= 32'hC0A80155;
                        dst_ip   <= 32'hC0A8010A;
                        protocol <= 8'd17;
                        src_port <= 16'd5000;
                        dst_port <= 16'd123;
                    end

                endcase

                if (packet_index == 3'd5)
                    packet_index <= 0;
                else
                    packet_index <= packet_index + 1'b1;

                // Packet generation indicator
                led[3] <= ~led[3];
            end
            else begin
                timer <= timer + 1'b1;
            end

            // Display firewall decision
            if (decision_valid) begin
                led[0] <= packet_allow;
                led[1] <= alarm;
                led[2] <= ~led[2];
            end
        end
    end

endmodule