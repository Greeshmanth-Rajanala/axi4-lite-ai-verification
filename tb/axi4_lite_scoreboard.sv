`ifndef AXI4_LITE_SCOREBOARD_SV
`define AXI4_LITE_SCOREBOARD_SV

class axi4_lite_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(axi4_lite_scoreboard)

    uvm_analysis_imp #(axi4_lite_seq_item, axi4_lite_scoreboard) ap_imp;
    
    // Golden memory model
    logic [31:0] mem [int];

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction

    virtual function void write(axi4_lite_seq_item item);
        if (item.dir == AXI4_WRITE) begin
            // Update golden model
            mem[item.addr] = item.data;
            `uvm_info("SCB_WRITE", $sformatf("Wrote data 0x%0h to addr 0x%0h", item.data, item.addr), UVM_MEDIUM)
        end else if (item.dir == AXI4_READ) begin
            // Check read data against golden model
            if (mem.exists(item.addr)) begin
                if (mem[item.addr] == item.data) begin
                    `uvm_info("SCB_PASS", $sformatf("Read MATCH at addr 0x%0h: Expected 0x%0h, Got 0x%0h", item.addr, mem[item.addr], item.data), UVM_HIGH)
                end else begin
                    `uvm_error("SCB_FAIL", $sformatf("Read MISMATCH at addr 0x%0h: Expected 0x%0h, Got 0x%0h", item.addr, mem[item.addr], item.data))
                end
            end else begin
                // Uninitialized memory read, could be default or X in real HW
                // We'll just log it for now
                `uvm_info("SCB_UNINIT", $sformatf("Read from uninitialized addr 0x%0h, Got 0x%0h", item.addr, item.data), UVM_MEDIUM)
            end
        end
    endfunction

endclass : axi4_lite_scoreboard

`endif
