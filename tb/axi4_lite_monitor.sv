`ifndef AXI4_LITE_MONITOR_SV
`define AXI4_LITE_MONITOR_SV

class axi4_lite_monitor extends uvm_monitor;
    `uvm_component_utils(axi4_lite_monitor)

    virtual axi4_lite_if vif;
    uvm_analysis_port #(axi4_lite_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual axi4_lite_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name(),".vif"});
        end
        ap = new("ap", this);
    endfunction

    task run_phase(uvm_phase phase);
        wait (vif.S_AXI_ARESETN == 1'b1);
        
        fork
            monitor_write();
            monitor_read();
        join
    endtask
    
    task monitor_write();
        axi4_lite_seq_item item;
        forever begin
            @(posedge vif.S_AXI_ACLK);
            if (vif.S_AXI_AWVALID && vif.S_AXI_AWREADY) begin
                item = axi4_lite_seq_item::type_id::create("item");
                item.dir = AXI4_WRITE;
                item.addr = vif.S_AXI_AWADDR;
                
                // Usually data is in the same or next cycle, wait if necessary
                while (!(vif.S_AXI_WVALID && vif.S_AXI_WREADY)) begin
                    @(posedge vif.S_AXI_ACLK);
                end
                
                item.data = vif.S_AXI_WDATA;
                item.strb = vif.S_AXI_WSTRB;
                
                // Wait for response
                while (!(vif.S_AXI_BVALID && vif.S_AXI_BREADY)) begin
                    @(posedge vif.S_AXI_ACLK);
                end
                item.resp = vif.S_AXI_BRESP;
                
                ap.write(item);
            end
        end
    endtask

    task monitor_read();
        axi4_lite_seq_item item;
        forever begin
            @(posedge vif.S_AXI_ACLK);
            if (vif.S_AXI_ARVALID && vif.S_AXI_ARREADY) begin
                item = axi4_lite_seq_item::type_id::create("item");
                item.dir = AXI4_READ;
                item.addr = vif.S_AXI_ARADDR;
                
                // Wait for data and response
                while (!(vif.S_AXI_RVALID && vif.S_AXI_RREADY)) begin
                    @(posedge vif.S_AXI_ACLK);
                end
                item.data = vif.S_AXI_RDATA;
                item.resp = vif.S_AXI_RRESP;
                
                ap.write(item);
            end
        end
    endtask

endclass : axi4_lite_monitor

`endif
