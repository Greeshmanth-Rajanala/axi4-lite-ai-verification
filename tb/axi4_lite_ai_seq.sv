`ifndef AXI4_LITE_AI_SEQ_SV
`define AXI4_LITE_AI_SEQ_SV

class axi4_lite_ai_seq extends uvm_sequence #(axi4_lite_seq_item);
    `uvm_object_utils(axi4_lite_ai_seq)

    function new(string name = "axi4_lite_ai_seq");
        super.new(name);
    endfunction

    // Fallback weights
    int weight_read_vs_write = 50;

    task read_weights_from_ai();
        int file;
        string line, json_str;
        
        // Very basic JSON parser for SystemVerilog (just looking for the value)
        file = $fopen("../scripts/ai_weights.json", "r");
        if (file) begin
            while (!$feof(file)) begin
                $fgets(line, file);
                // Basic string matching to find the weight (hacky but works for demo)
                // e.g., "weight_read_vs_write": 30
                if (match_string(line, "weight_read_vs_write")) begin
                    weight_read_vs_write = extract_val(line);
                    `uvm_info("AI_SEQ", $sformatf("Updated AI Weight: Read vs Write = %0d", weight_read_vs_write), UVM_LOW)
                end
            end
            $fclose(file);
        end else begin
            `uvm_warning("AI_SEQ", "Could not open ai_weights.json. Using previous/default weights.")
        end
    endtask

    // Helper functions for pseudo-JSON parsing
    function bit match_string(string str, string pat);
        int pos = 0;
        // Simple substring check
        for (int i=0; i<str.len(); i++) begin
            if (str.substr(i, i+pat.len()-1) == pat) return 1;
        end
        return 0;
    endfunction
    
    function int extract_val(string str);
        // Extracts digits after a colon
        int val = 0;
        int i = 0;
        while (i < str.len() && str[i] != ":") i++;
        i++; // skip colon
        while (i < str.len() && (str[i] == " " || str[i] == "\t")) i++;
        while (i < str.len() && str[i] >= "0" && str[i] <= "9") begin
            val = val * 10 + (str[i] - "0");
            i++;
        end
        return val;
    endfunction

    task body();
        axi4_lite_seq_item item;
        
        repeat(100) begin
            // Every 10 iterations, update weights from AI
            if (m_sequencer.get_parent().get_name() != "" /* pseudo tick */) begin
                read_weights_from_ai();
            end
            
            item = axi4_lite_seq_item::type_id::create("item");
            start_item(item);
            
            // Apply AI weights to the transaction constraint
            if (!item.randomize() with {
                weight_read_vs_write == local::weight_read_vs_write;
            }) begin
                `uvm_error("AI_SEQ", "Randomization failed")
            end
            
            finish_item(item);
            
            // Simulate sending coverage data back (in a real scenario, the Subscriber/Coverage collector does this)
            // We'll let the coverage collector handle the file writing.
        end
    endtask

endclass : axi4_lite_ai_seq

`endif
