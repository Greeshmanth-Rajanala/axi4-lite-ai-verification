`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "axi4_lite_if.sv"
`include "axi4_lite_seq_item.sv"
`include "axi4_lite_ai_seq.sv"
`include "axi4_lite_driver.sv"
`include "axi4_lite_monitor.sv"
`include "axi4_lite_agent.sv"
`include "axi4_lite_scoreboard.sv"
`include "axi4_lite_coverage.sv"
`include "axi4_lite_env.sv"
`include "axi4_lite_test.sv"

module tb_top;

    logic clk;
    logic reset_n;

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100MHz clock
    end

    // Reset generation
    initial begin
        reset_n = 0;
        #20 reset_n = 1;
    end

    // Interface instantiation
    axi4_lite_if intf (
        .S_AXI_ACLK(clk),
        .S_AXI_ARESETN(reset_n)
    );

    // DUT instantiation
    axi4_lite_slave #(
        .C_S_AXI_DATA_WIDTH(32),
        .C_S_AXI_ADDR_WIDTH(32),
        .MEM_DEPTH(1024)
    ) dut (
        .S_AXI_ACLK(intf.S_AXI_ACLK),
        .S_AXI_ARESETN(intf.S_AXI_ARESETN),
        
        .S_AXI_AWADDR(intf.S_AXI_AWADDR),
        .S_AXI_AWPROT(intf.S_AXI_AWPROT),
        .S_AXI_AWVALID(intf.S_AXI_AWVALID),
        .S_AXI_AWREADY(intf.S_AXI_AWREADY),
        
        .S_AXI_WDATA(intf.S_AXI_WDATA),
        .S_AXI_WSTRB(intf.S_AXI_WSTRB),
        .S_AXI_WVALID(intf.S_AXI_WVALID),
        .S_AXI_WREADY(intf.S_AXI_WREADY),
        
        .S_AXI_BRESP(intf.S_AXI_BRESP),
        .S_AXI_BVALID(intf.S_AXI_BVALID),
        .S_AXI_BREADY(intf.S_AXI_BREADY),
        
        .S_AXI_ARADDR(intf.S_AXI_ARADDR),
        .S_AXI_ARPROT(intf.S_AXI_ARPROT),
        .S_AXI_ARVALID(intf.S_AXI_ARVALID),
        .S_AXI_ARREADY(intf.S_AXI_ARREADY),
        
        .S_AXI_RDATA(intf.S_AXI_RDATA),
        .S_AXI_RRESP(intf.S_AXI_RRESP),
        .S_AXI_RVALID(intf.S_AXI_RVALID),
        .S_AXI_RREADY(intf.S_AXI_RREADY)
    );

    // UVM Start
    initial begin
        uvm_config_db#(virtual axi4_lite_if)::set(null, "uvm_test_top.env.agent.*", "vif", intf);
        run_test("axi4_lite_rand_test");
    end

endmodule
