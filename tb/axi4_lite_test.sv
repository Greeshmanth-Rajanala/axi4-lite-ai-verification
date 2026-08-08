`ifndef AXI4_LITE_TEST_SV
`define AXI4_LITE_TEST_SV

class axi4_lite_base_test extends uvm_test;
    `uvm_component_utils(axi4_lite_base_test)

    axi4_lite_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = axi4_lite_env::type_id::create("env", this);
    endfunction

    // Base test doesn't generate stimulus, it just sets up the environment
endclass : axi4_lite_base_test

// A simple random test
class axi4_lite_rand_test extends axi4_lite_base_test;
    `uvm_component_utils(axi4_lite_rand_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        axi4_lite_seq_item item;
        phase.raise_objection(this);
        
        repeat(100) begin
            item = axi4_lite_seq_item::type_id::create("item");
            item.randomize();
            env.agent.sequencer.execute_item(item);
        end
        
        phase.drop_objection(this);
    endtask

endclass : axi4_lite_rand_test

// AI-driven test
class axi4_lite_ai_test extends axi4_lite_base_test;
    `uvm_component_utils(axi4_lite_ai_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        axi4_lite_ai_seq seq;
        phase.raise_objection(this);
        
        seq = axi4_lite_ai_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        
        phase.drop_objection(this);
    endtask

endclass : axi4_lite_ai_test

`endif
