import json
import time
import os
import random

# File paths for IPC between SV and Python
COVERAGE_FILE = "coverage_feedback.json"
WEIGHTS_FILE = "ai_weights.json"

class AIAgent:
    def __init__(self):
        # Initial weights for sequence generation
        # e.g., read vs write ratio
        self.weights = {
            "weight_read_vs_write": 50, # 50% reads, 50% writes
            "target_addr_region": 0     # 0=low, 1=mid, 2=high
        }
        
        # State tracking
        self.coverage_history = []
        
    def read_coverage(self):
        if not os.path.exists(COVERAGE_FILE):
            return None
            
        try:
            with open(COVERAGE_FILE, 'r') as f:
                data = json.load(f)
            return data
        except (json.JSONDecodeError, IOError):
            return None
            
    def write_weights(self):
        with open(WEIGHTS_FILE, 'w') as f:
            json.dump(self.weights, f)
            
    def optimize(self, cov_data):
        # A simplistic Q-learning/Heuristic approach for the demonstration
        # If write coverage is low, increase write weight.
        # If a specific address region is uncovered, target it.
        
        reads = cov_data.get('reads', 0)
        writes = cov_data.get('writes', 0)
        
        if reads + writes > 0:
            # If writes are lagging behind reads, increase write weight
            if writes < reads * 0.8:
                self.weights["weight_read_vs_write"] = max(10, self.weights["weight_read_vs_write"] - 10)
            # If reads are lagging behind writes, increase read weight
            elif reads < writes * 0.8:
                self.weights["weight_read_vs_write"] = min(90, self.weights["weight_read_vs_write"] + 10)
        
        print(f"[AI Agent] Analyzed Coverage (R:{reads}, W:{writes}). Adjusting weights -> {self.weights}")
        self.write_weights()

def main():
    print("Starting AI Verification Agent...")
    agent = AIAgent()
    
    # Write initial weights
    agent.write_weights()
    
    # Loop and monitor coverage file
    while True:
        # In a real setup, we'd use sockets or named pipes. 
        # Here we poll for updates for simplicity.
        cov_data = agent.read_coverage()
        if cov_data:
            # If a flag indicates simulation is done, we break
            if cov_data.get("sim_done", False):
                print("Simulation finished. AI Agent exiting.")
                break
                
            agent.optimize(cov_data)
            
            # Delete the file so we don't read it twice immediately
            try:
                os.remove(COVERAGE_FILE)
            except:
                pass
                
        time.sleep(1) # Sleep to prevent busy waiting

if __name__ == "__main__":
    main()
