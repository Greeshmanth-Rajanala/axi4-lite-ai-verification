`ifndef AXI4_LITE_DRIVER_SV
`define AXI4_LITE_DRIVER_SV

class axi4_lite_driver extends uvm_driver #(axi4_lite_seq_item);
    `uvm_component_utils(axi4_lite_driver)

    virtual axi4_lite_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual axi4_lite_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name(),".vif"});
        end
    endfunction

    task run_phase(uvm_phase phase);
        // Initialize interface
        vif.S_AXI_AWVALID <= 0;
        vif.S_AXI_WVALID  <= 0;
        vif.S_AXI_BREADY  <= 0;
        vif.S_AXI_ARVALID <= 0;
        vif.S_AXI_RREADY  <= 0;
        
        wait (vif.S_AXI_ARESETN == 1'b1);
        
        forever begin
            seq_item_port.get_next_item(req);
            
            if (req.dir == AXI4_WRITE) begin
                drive_write(req);
            end else begin
                drive_read(req);
            end
            
            seq_item_port.item_done();
        end
    endtask
    
    task drive_write(axi4_lite_seq_item req);
        @(posedge vif.S_AXI_ACLK);
        
        // Drive Address
        vif.S_AXI_AWADDR  <= req.addr;
        vif.S_AXI_AWVALID <= 1'b1;
        
        // Drive Data
        vif.S_AXI_WDATA   <= req.data;
        vif.S_AXI_WSTRB   <= req.strb;
        vif.S_AXI_WVALID  <= 1'b1;
        
        vif.S_AXI_BREADY  <= 1'b1;
        
        // Wait for ready signals
        fork
            begin
                wait(vif.S_AXI_AWREADY == 1'b1);
                @(posedge vif.S_AXI_ACLK);
                vif.S_AXI_AWVALID <= 1'b0;
            end
            begin
                wait(vif.S_AXI_WREADY == 1'b1);
                @(posedge vif.S_AXI_ACLK);
                vif.S_AXI_WVALID <= 1'b0;
            end
        join
        
        // Wait for response
        wait(vif.S_AXI_BVALID == 1'b1);
        req.resp = vif.S_AXI_BRESP;
        @(posedge vif.S_AXI_ACLK);
        vif.S_AXI_BREADY <= 1'b0;
        
    endtask
    
    task drive_read(axi4_lite_seq_item req);
        @(posedge vif.S_AXI_ACLK);
        
        // Drive Address
        vif.S_AXI_ARADDR  <= req.addr;
        vif.S_AXI_ARVALID <= 1'b1;
        
        vif.S_AXI_RREADY  <= 1'b1;
        
        // Wait for ready
        wait(vif.S_AXI_ARREADY == 1'b1);
        @(posedge vif.S_AXI_ACLK);
        vif.S_AXI_ARVALID <= 1'b0;
        
        // Wait for response and data
        wait(vif.S_AXI_RVALID == 1'b1);
        req.data = vif.S_AXI_RDATA;
        req.resp = vif.S_AXI_RRESP;
        @(posedge vif.S_AXI_ACLK);
        vif.S_AXI_RREADY <= 1'b0;
    endtask

endclass : axi4_lite_driver

`endif
