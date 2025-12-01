# D Flip-Flop Design and Verification (SystemVerilog)

## Overview

This project demonstrates the design and verification of a **D Flip-Flop (D-FF)** using SystemVerilog.  
The RTL is implemented and simulated in **Vivado (XSim)**, while the verification environment is built using **SystemVerilog classes** — including Generator, Driver, Monitor, and Scoreboard.

---

## Design Details

- **Design File:** `D_ff.sv`
- **Interface:** `dff_if` (connects DUT and testbench)
- **Functionality:**  
  On every positive clock edge, the output `dout` follows the input `din` when `rst` is low.  
  When `rst` is asserted high, the output resets to 0.

**Source:** `src/D_ff.sv`

```systemverilog
module D_ff(
  dff_if vif
);
  always_ff @(posedge vif.clk)
  begin
    if (vif.rst == 1)
      vif.dout <= 0;
    else
      vif.dout <= vif.din;
  end
endmodule
