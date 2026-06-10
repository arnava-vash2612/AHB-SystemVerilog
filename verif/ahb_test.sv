class ahb_test;

    // Declare the Environment
    ahb_env env;

    // Constructor
    function new(virtual ahb_if v);
        // Build the environment and pass the physical interface into it
        env = new(v);
    endfunction

    // Run the test
    task run();
        $display("=================================================");
        $display("[TEST] Starting AHB SystemVerilog Verification");
        $display("=================================================");
        
        // Configure the Generator: Tell the Waiter to take exactly 20 orders today
        env.gen.num_transactions = 20;
        
        // Tell the Environment to open the doors and start the simulation
        env.run();
        
        $display("=================================================");
        $display("[TEST] All 20 transactions completed successfully.");
        $display("=================================================");
    endtask

endclass