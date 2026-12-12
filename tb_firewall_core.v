`timescale 1ns / 1ps

module tb_firewall_core;

    reg clk;
    reg rst;
    reg packet_valid;

    reg [31:0] src_ip;
    reg [31:0] dst_ip;
    reg [7:0]  protocol;
    reg [15:0] src_port;
    reg [15:0] dst_port;

    wire decision_valid;
    wire packet_allow;
    wire alarm;

    wire [31:0] allowed_count;
    wire [31:0] dropped_count;

    integer checks;
    integer failures;

    Firewall_code dut (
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

    // 100 MHz testbench clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Send one packet and check its result
    task send_packet;
        input [31:0] test_src_ip;
        input [31:0] test_dst_ip;
        input [7:0]  test_protocol;
        input [15:0] test_src_port;
        input [15:0] test_dst_port;

        input expected_allow;
        input expected_alarm;
        input [31:0] expected_allowed;
        input [31:0] expected_dropped;

        begin
            @(negedge clk);

            src_ip = test_src_ip;
            dst_ip = test_dst_ip;
            protocol = test_protocol;
            src_port = test_src_port;
            dst_port = test_dst_port;
            packet_valid = 1'b1;

            @(posedge clk);
            #1;

            checks = checks + 1;

            if ((decision_valid !== 1'b1) ||
                (packet_allow !== expected_allow) ||
                (alarm !== expected_alarm) ||
                (allowed_count !== expected_allowed) ||
                (dropped_count !== expected_dropped)) begin

                failures = failures + 1;
                $display("FAIL: Packet check %0d", checks);
            end
            else begin
                $display("PASS: Packet check %0d", checks);
            end

            @(negedge clk);
            packet_valid = 1'b0;
        end
    endtask

    initial begin
        checks = 0;
        failures = 0;

        rst = 1'b1;
        packet_valid = 1'b0;

        src_ip = 0;
        dst_ip = 0;
        protocol = 0;
        src_port = 0;
        dst_port = 0;

        // Reset check
        repeat (2) @(posedge clk);
        #1;

        checks = checks + 1;

        if ((allowed_count !== 0) ||
            (dropped_count !== 0) ||
            (decision_valid !== 0)) begin
            failures = failures + 1;
            $display("FAIL: Reset check");
        end
        else begin
            $display("PASS: Reset check");
        end

        @(negedge clk);
        rst = 0;

        // Test 1: Valid TCP packet
        send_packet(
            32'hC0A80114, 32'hC0A8010A,
            8'd6, 16'd4000, 16'd502,
            1'b1, 1'b0, 32'd1, 32'd0
        );

        // Test 2: Valid UDP packet
        send_packet(
            32'hC0A8011E, 32'hC0A8010A,
            8'd17, 16'd5000, 16'd123,
            1'b1, 1'b0, 32'd2, 32'd0
        );

        // Test 3: Invalid source IP
        send_packet(
            32'hC0A80155, 32'hC0A8010A,
            8'd6, 16'd4000, 16'd502,
            1'b0, 1'b1, 32'd2, 32'd1
        );

        // Test 4: Invalid destination IP
        send_packet(
            32'hC0A80114, 32'hC0A80199,
            8'd6, 16'd4000, 16'd502,
            1'b0, 1'b1, 32'd2, 32'd2
        );

        // Test 5: Invalid protocol
        send_packet(
            32'hC0A80114, 32'hC0A8010A,
            8'd1, 16'd4000, 16'd502,
            1'b0, 1'b1, 32'd2, 32'd3
        );

        // Test 6: Invalid destination port
        send_packet(
            32'hC0A80114, 32'hC0A8010A,
            8'd6, 16'd4000, 16'd80,
            1'b0, 1'b1, 32'd2, 32'd4
        );

        // Test 7: Unmatched UDP source
        send_packet(
            32'hC0A80155, 32'hC0A8010A,
            8'd17, 16'd5000, 16'd123,
            1'b0, 1'b1, 32'd2, 32'd5
        );

        $display("--------------------------------");
        $display("Total checks : %0d", checks);
        $display("Failures     : %0d", failures);
        $display("Allowed      : %0d", allowed_count);
        $display("Dropped      : %0d", dropped_count);
        $display("--------------------------------");

        if (failures == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED");

        $finish;
    end

endmodule