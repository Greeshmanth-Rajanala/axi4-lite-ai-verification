`ifndef AXI4_LITE_SEQ_ITEM_SV
`define AXI4_LITE_SEQ_ITEM_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

typedef enum {AXI4_READ, AXI4_WRITE} axi4_dir_e;

class axi4_lite_seq_item #(parameter int ADDR_WIDTH=32, DATA_WIDTH=32) extends uvm_sequence_item;
    
    // Physical Fields
    rand logic [ADDR_WIDTH-1:0] addr;
    rand logic [DATA_WIDTH-1:0] data;
    rand logic [(DATA_WIDTH/8)-1:0] strb;
    rand axi4_dir_e dir;
    
    // Response
    logic [1:0] resp;

    // AI/ML weighting fields - these can be manipulated by Python later
    int unsigned weight_read_vs_write = 50; 
    
    // Constraints
    constraint c_align {
        if (DATA_WIDTH == 32) {
            addr[1:0] == 2'b00; // 32-bit aligned
        }
    }
    
    constraint c_dir {
        dir dist { AXI4_READ := weight_read_vs_write, AXI4_WRITE := (100 - weight_read_vs_write) };
    }
    
    constraint c_strb {
        strb == '1; // Default to full word access for simplicity initially
    }

    // UVM Factory Registration
    `uvm_object_param_utils_begin(axi4_lite_seq_item#(ADDR_WIDTH, DATA_WIDTH))
        `uvm_field_int(addr, UVM_ALL_ON)
        `uvm_field_int(data, UVM_ALL_ON)
        `uvm_field_int(strb, UVM_ALL_ON)
        `uvm_field_enum(axi4_dir_e, dir, UVM_ALL_ON)
        `uvm_field_int(resp, UVM_ALL_ON)
    `uvm_object_utils_end

    // Constructor
    function new(string name = "axi4_lite_seq_item");
        super.new(name);
    endfunction

endclass : axi4_lite_seq_item

`endif
