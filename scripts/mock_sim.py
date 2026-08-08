import json
import time
import os

COVERAGE_FILE = "coverage_feedback.json"

def main():
    print("Starting Mock SystemVerilog Simulator...")
    
    # We will send 5 rounds of fake coverage data
    # We'll intentionally skew it so the AI Agent has to correct it
    mock_data_rounds = [
        {"reads": 10, "writes": 2},   # Way too many reads
        {"reads": 20, "writes": 4},   # Still too many reads
        {"reads": 25, "writes": 15},  # Writes are catching up
        {"reads": 30, "writes": 28},  # Almost balanced
        {"sim_done": True}            # Tell AI to exit
    ]
    
    for i, data in enumerate(mock_data_rounds):
        print(f"Round {i+1}: Sending coverage data to AI Agent: {data}")
        with open(COVERAGE_FILE, "w") as f:
            json.dump(data, f)
            
        # Wait 3 seconds before sending the next round so you can see the AI react
        time.sleep(3)

if __name__ == "__main__":
    main()
