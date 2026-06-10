class ahb_env;

    // 1. Hire the Workers
    ahb_generator  gen;
    ahb_driver     drv;
    ahb_monitor    mon;
    ahb_scoreboard scb;

    // 2. Build the Communication Infrastructure
    mailbox #(ahb_transaction) gen2drv;
    mailbox #(ahb_transaction) mon2scb;
    event drv_done;

    // The virtual interface to connect the Chef/Inspector to the hardware Grill
    virtual ahb_if vif;

    // Constructor: Assemble the building
    function new(virtual ahb_if v);
        this.vif = v;
        
        // Create the mailboxes and events
        gen2drv = new();
        mon2scb = new();
        
        // Pass the mailboxes, events, and interface to the workers so they can talk
        gen = new(gen2drv, drv_done);
        drv = new(vif, gen2drv, drv_done);
        mon = new(vif, mon2scb);
        scb = new(mon2scb);
    endfunction

    // Open the doors for business
    task run();
        $display("[ENVIRONMENT] Opening the restaurant. Starting all workers...");
        
        // We use fork...join_any to start all workers at the exact same time
        fork
            gen.run();
            drv.run();
            mon.run();
            scb.run();
        join_any
        
        // The Generator finishes when it reaches its transaction limit.
        // Once the Generator is done, the test is over.
    endtask

endclass