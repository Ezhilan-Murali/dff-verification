`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2025 03:39:52 AM
// Design Name: 
// Module Name: D_ff
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module D_ff(
dff_if vif
    );

 always_ff @(posedge vif.clk)
   begin
  		if(vif.rst == 1)
  			vif.dout <= 0;
  
 		else vif.dout <= vif.din;
     
   end
  
  
endmodule


interface dff_if;
  
  logic rst;
  logic clk;
  logic din;
  logic dout;
  
endinterface