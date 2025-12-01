`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2025 03:43:04 AM
// Design Name: 
// Module Name: D_ff_TB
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
class transaction;
  
  rand logic din;
  logic dout;
  
  //constraint value{};
  
  function transaction copy();
    
    copy = new();
    copy.din = this.din;
    copy.dout = this.dout;
    
  endfunction
  
  function void display(string mod);
    
    $display("[%0s]: Din = %d, Dout = %0d", mod, din, dout);
    
  endfunction
  
endclass

class generator;
  
  transaction trans;
  mailbox #(transaction) mbx;
  mailbox #(transaction) mbx_sb;
  event done;
  event sb;
  int count;
  
  function new(mailbox #(transaction) mbx, mailbox #(transaction) mbx_sb);
    
    trans = new();
    this.mbx = mbx;
    this.mbx_sb = mbx_sb;
    
  endfunction
  
  task run();
    
    repeat(count)
    begin
        assert(trans.randomize()) else $error("Randomization failed");
          if ($urandom_range(0, 3) == 0) begin
      // 1 in 4 chance to make din = 'x
      trans.din = 1'bx;
    end
        mbx.put(trans.copy());
        mbx_sb.put(trans.copy());
        trans.display("GEN");
        @(sb);
      
    end
    -> done;
    
  endtask
  
endclass


class driver;
  transaction data;
  mailbox #(transaction) mbx;
  //mailbox #(transaction) mbx_sb;
  virtual dff_if vif;
  
  function new(mailbox #(transaction) mbx);
  	this.mbx = mbx;
  endfunction
  
  task reset();
      vif.rst <= 1;
    repeat(1) @(posedge vif.clk);
      $display("Reset done");
      @(posedge vif.clk);
      vif.rst <= 0;
  endtask
  
  
  task run();
      forever begin
        mbx.get(data);
        vif.din <= data.din;
        @(posedge vif.clk);
        data.display("DRV");
        //vif.din <= 0;
        @(posedge vif.clk);
      end
      endtask
 
endclass
      
      
class monitor;
  
  transaction trans_m;
  mailbox #(transaction) mbx_m;
  virtual dff_if vif;
  
  
  function new(mailbox #(transaction) mbx_m);
    this.mbx_m = mbx_m;
  endfunction
  
  task run();
    forever begin
      trans_m = new();
      repeat(2) @(posedge vif.clk);
      trans_m.din = vif.din;
      trans_m.dout = vif.dout;
      trans_m.display("MON");
      mbx_m.put(trans_m);
    end
  endtask
  
endclass
      
      
class scoreboard;
  transaction trans_gen;
  transaction trans_mon;
  mailbox #(transaction) mbx_sb;
  mailbox #(transaction) mbx_m;
  //virtual dff_if;
  event sb;
  
  function new(mailbox #(transaction) mbx_sb, mailbox #(transaction) mbx_m);
    this.mbx_sb = mbx_sb;
    this.mbx_m = mbx_m;
    
    endfunction
    
  task run();
      forever begin
        //repeat(3); @(posedge vif.clk);
        mbx_m.get(trans_mon);
        mbx_sb.get(trans_gen);
        trans_gen.display("ref");
        trans_mon.display("score");
        if((trans_mon.dout === trans_gen.din) || (trans_gen.din === 1'bx && trans_mon.dout === 1'bx ) ) 
          begin
          $display("The value matched");
          $display("---------------");
         
        end
        else begin 
          $display("The value failed"); $display("---------------"); 
        end
        
        ->sb;
      end
    endtask
  
endclass
      
      
class environment;
  //class objects
  generator gen;
  driver drv;
  monitor mon;
  scoreboard sco;
  
  //mailbox objects;
  mailbox #(transaction) mbx_gd;
  mailbox #(transaction) mbx_gs;
  mailbox #(transaction) mbx_ms;
  
  //interface obj;
  virtual dff_if vif;
  
  event next;
  
  //custom construction with interface obj;
  function new(virtual dff_if vif);
    
    //mailbox initialization
    mbx_gd = new();
    mbx_gs = new();
    mbx_ms = new();
    
    //class constructor;
    gen = new(mbx_gd, mbx_gs);
    drv = new(mbx_gd);
    mon = new(mbx_ms);
    sco = new(mbx_gs, mbx_ms);
    
    //interface linking
    this.vif = vif;
    mon.vif = this.vif;
    drv.vif = this.vif;
    
    //events linking
    gen.sb = next;
    sco.sb = next;
    
  endfunction
  
  
  task pre_test();
    drv.reset();
  endtask
  
  task test();
    
    fork 
      gen.run();
      drv.run();
      mon.run();
      sco.run();
    join_none
    
  endtask
  
  task post_test();
    wait(gen.done.triggered);
    $finish();
  endtask
  
  task run();
    pre_test();
    fork
    test();
    post_test();
    join
  endtask
  
endclass
      



module D_ff_TB;
  environment env;
  dff_if vif();
  
  D_ff dut(vif);
  
  initial begin
  env = new(vif);
  env.gen.count = 5;
  env.run();
  end
  
  initial begin
    vif.clk <= 0;
  end
  
  always #10 vif.clk <= ~vif.clk;
    
  
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
  end
endmodule
