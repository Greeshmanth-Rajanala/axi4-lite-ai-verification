import os
import subprocess
import sys
import shutil

def run_questa():
    print("Found 'vsim'. Running with Questa/ModelSim...")
    
    # Create work library
    subprocess.run(["vlib", "work"], check=True)
    
    # Compile RTL and TB
    rtl_files = ["../rtl/axi4_lite_slave.sv"]
    tb_files = ["../tb/tb_top.sv"]
    
    # vlog -sv -L mtiUvm -timescale 1ns/1ps +incdir+../tb ../rtl/axi4_lite_slave.sv ../tb/tb_top.sv
    vlog_cmd = ["vlog", "-sv", "+incdir+../tb", "-timescale", "1ns/1ps"]
    
    # Depending on the installation, UVM might be precompiled, try simple include first
    print("Compiling design...")
    subprocess.run(vlog_cmd + rtl_files + tb_files, check=True)
    
    # Run simulation
    print("Running simulation...")
    # vsim -c -do "run -all; quit" tb_top
    subprocess.run(["vsim", "-c", "tb_top", "-do", "run -all; quit"], check=True)

def main():
    os.chdir(os.path.dirname(os.path.abspath(__file__)))
    
    # Check if Questa/ModelSim is available
    if shutil.which("vsim"):
        run_questa()
    else:
        print("Error: Could not find 'vsim' in your system PATH.")
        print("Please ensure you have a SystemVerilog simulator (like Siemens Questa or ModelSim) installed and added to your environment variables.")
        print("If you are using a different simulator (like VCS or Xcelium), please modify this script or use the appropriate Makefile.")

if __name__ == "__main__":
    main()
