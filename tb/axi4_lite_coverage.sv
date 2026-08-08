`ifndef AXI4_LITE_COVERAGE_SV
`define AXI4_LITE_COVERAGE_SV

class axi4_lite_coverage extends uvm_subscriber #(axi4_lite_seq_item);
    `uvm_component_utils(axi4_lite_coverage)

    axi4_lite_seq_item tr;
    int write_count = 0;
    int read_count = 0;

    // Covergroup for AXI4-Lite basic properties
    covergroup cg_axi4_lite;
        option.per_instance = 1;
        
        // Cover Directions
        cp_dir: coverpoint tr.dir {
            bins write = {AXI4_WRITE};
            bins read  = {AXI4_READ};
        }
        
        // Cover address ranges (assuming a 1024-word memory)
        cp_addr: coverpoint tr.addr {
            bins low_range  = {[0:1023]};
            bins mid_range  = {[1024:2047]};
            bins high_range = {[2048:$]};
        }
        
        // Cross coverage
        cross cp_dir, cp_addr;
        
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_axi4_lite = new();
    endfunction

    function void write(axi4_lite_seq_item t);
        tr = t;
        cg_axi4_lite.sample();
        
        if (tr.dir == AXI4_WRITE) write_count++;
        else read_count++;
        
        // Write coverage to file every 10 transactions
        if ((write_count + read_count) % 10 == 0) begin
            dump_coverage_to_file();
        end
    endfunction

    function void dump_coverage_to_file();
        int file;
        file = $fopen("../scripts/coverage_feedback.json", "w");
        if (file) begin
            $fdisplay(file, "{");
            $fdisplay(file, "  \"writes\": %0d,", write_count);
            $fdisplay(file, "  \"reads\": %0d", read_count);
            $fdisplay(file, "}");
            $fclose(file);
        end
    endfunction

endclass : axi4_lite_coverage

`endif
