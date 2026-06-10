// ============================================================================
// File Name: tb_top.sv
// Description: The highest level physical module. This is where the hardware
//              (Verilog) and software (SystemVerilog) are wired together.
// ============================================================================
module tb_top;

    // -----------------------------------------
    // 1. Electricity (Clock and Reset Generation)
    // -----------------------------------------
    logic HCLK;
    logic HRESETn;

    initial begin
        HCLK = 0;
        forever #5 HCLK = ~HCLK; // Generates a 100MHz clock
    end

    initial begin
        HRESETn = 0;      // Hold reset low to clear all logic
        #15 HRESETn = 1;  // Release reset after 15ns
    end

    // -----------------------------------------
    // 2. The Physical Cables (The Interface)
    // -----------------------------------------
    ahb_if vif(HCLK, HRESETn);

    // -----------------------------------------
    // 3. The Hardware Equipment (DUT Instantiations)
    // -----------------------------------------
    master_ahb_wrap u_master (
        .HCLK(vif.HCLK), .HRESETn(vif.HRESETn), .HREADY(vif.HREADY),
        .HRESP(vif.HRESP), .HRDATA(vif.HRDATA), .data_top(vif.data_top),
        .write_top(vif.write_top), .enb(vif.enb), .addr_top(vif.addr_top),
        .wrap_enb(vif.wrap_enb), .HADDR(vif.HADDR), .HWRITE(vif.HWRITE),
        .HSIZE(vif.HSIZE), .HBURST(vif.HBURST), .HTRANS(vif.HTRANS),
        .HWDATA(vif.HWDATA), .fifo_empty(vif.fifo_empty)
    );

    slave_ahb_memory u_slave (
        .HCLK(vif.HCLK), .HRESETn(vif.HRESETn), .HSEL(1'b1),            
        .HREADY(1'b1), .HWRITE(vif.HWRITE), .HTrans(vif.HTRANS),
        .HADDR(vif.HADDR), .HWDATA(vif.HWDATA), .HREADYOUT(vif.HREADY),
        .HRESP(vif.HRESP), .HRDATA(vif.HRDATA)
    );

    // -----------------------------------------
    // 4. The Software Testbench
    // -----------------------------------------
    ahb_test test;

    initial begin
        // Wait for reset to finish
        @(posedge HRESETn);
        
        // Build the software test and hand it the physical cables (vif)
        test = new(vif);
        
        // Run the simulation
        test.run();
        
        #100 $finish;
    end

    // -----------------------------------------
    // 5. Security Cameras (Waveform Dumping)
    // -----------------------------------------
    initial begin
        $dumpfile("ahb_system_waveforms.vcd");
        // FIXED: Using level 1 dump for tb_top to avoid crashing commercial simulators 
        // by accidentally trying to dump SystemVerilog software classes into the VCD.
        $dumpvars(1, tb_top);
        $dumpvars(0, tb_top.u_master);
        $dumpvars(0, tb_top.u_slave);
    end

endmodule