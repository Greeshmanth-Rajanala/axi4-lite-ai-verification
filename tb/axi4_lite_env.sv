`ifndef AXI4_LITE_ENV_SV
`define AXI4_LITE_ENV_SV

class axi4_lite_env extends uvm_env;
    `uvm_component_utils(axi4_lite_env)

    axi4_lite_agent agent;
    axi4_lite_scoreboard scoreboard;
    axi4_lite_coverage coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = axi4_lite_agent::type_id::create("agent", this);
        scoreboard = axi4_lite_scoreboard::type_id::create("scoreboard", this);
        coverage = axi4_lite_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.ap_imp);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass : axi4_lite_env

`endif
