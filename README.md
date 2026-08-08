# AI-Driven UVM Verification of an AXI4-Lite Memory Controller

This project was built to explore how we can use machine learning (specifically, a closed-loop feedback system) to optimize constraint-random test generation in SystemVerilog UVM. 

Standard UVM environments rely heavily on purely random or constrained-random stimulus, which can waste a lot of simulation cycles hitting the same coverage bins over and over. My goal here was to bridge a UVM testbench with a Python-based agent to dynamically adjust the testbench constraints on the fly based on real-time coverage feedback.

## What's in here?

- **`rtl/`**: A basic AXI4-Lite Memory Controller (the Design Under Test) written in SystemVerilog.
- **`tb/`**: A full UVM environment including a driver, monitor, agent, scoreboard (with a golden model for data integrity checking), and a custom coverage subscriber.
- **`scripts/`**: A Python script (`ai_agent.py`) that analyzes coverage data and updates the randomization weights.

## How it works

Instead of hardcoding constraints or using static distributions in the SystemVerilog sequences, the UVM coverage subscriber periodically dumps the current coverage metrics (e.g., the ratio of reads to writes, or memory regions hit) into a JSON file. 

The Python agent runs alongside the simulation, reads this file, and calculates new weights to target the missing coverage holes. It writes these updated weights back to a file, which the active UVM sequence (`axi4_lite_ai_seq.sv`) reads to update its internal `dist` constraints dynamically.

This creates a closed-loop system where the simulator is actively pushed toward 100% coverage by the Python agent.

## Running the project

If you have Questa/ModelSim installed, you can use the provided script to compile and run:

```bash
cd scripts
python run_sim.py
```

In a separate terminal, start the AI agent to watch the coverage feedback loop in action:

```bash
cd scripts
python ai_agent.py
```

*(Note: For demonstration without a full EDA setup, I also included a `mock_sim.py` that feeds fake coverage data to the agent so you can test the Python logic independently).*
