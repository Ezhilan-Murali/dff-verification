\# D Flip-Flop Design and Verification (SystemVerilog)



\## Overview

This project demonstrates the design and verification of a \*\*D Flip-Flop (D-FF)\*\* using SystemVerilog.  

The RTL is implemented and simulated in \*\*Vivado (XSim)\*\*, while the verification environment is built using \*\*SystemVerilog classes\*\* — including Generator, Driver, Monitor, and Scoreboard.



---



\## Design Details



\- \*\*Design File:\*\* `D\_ff.sv`

\- \*\*Interface:\*\* `dff\_if` (connects DUT and testbench)

\- \*\*Functionality:\*\*  

&nbsp; On every positive clock edge, the output `dout` follows the input `din` when `rst` is low.  

&nbsp; When `rst` is asserted high, the output resets to 0.



\*\*Source:\*\* `src/D\_ff.sv`



```systemverilog

always\_ff @(posedge vif.clk)

&nbsp; if (vif.rst)

&nbsp;   vif.dout <= 1'b0;

&nbsp; else

&nbsp;   vif.dout <= vif.din;

