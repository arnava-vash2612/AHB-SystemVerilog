// ============================================================================
// File Name: ahb_generator.sv
// Description: The "Waiter". Generates randomized transactions and sends 
//              them to the Driver via a mailbox.
// ============================================================================
class ahb_generator;
    
    rand int num_transactions; 
    
    // The mailbox (ticket rail) to send orders to the Chef
    mailbox #(ahb_transaction) gen2drv;
    // The event (service bell) to know when the Chef is done
    event drv_done;

    // Constructor: Connect the communication lines
    function new(mailbox #(ahb_transaction) g2d, event done);
        this.gen2drv = g2d;
        this.drv_done = done;
    endfunction

    // Run task: Create the orders
    task run();
        $display("[GENERATOR] Starting generation of %0d transactions...", num_transactions);
        
        for (int i = 0; i < num_transactions; i++) begin
            ahb_transaction tx = new();
            
            // Randomize the transaction. 
            // FIXED: Added '1,' exit code for strict commercial simulators.
            if (!tx.randomize()) begin
                $fatal(1, "[GENERATOR] Randomization failed!"); 
            end
            
            // Send the order to the Driver
            gen2drv.put(tx);
            
            // Wait for the Driver to ring the bell saying they finished the order
            @(drv_done); 
        end
        
        $display("[GENERATOR] Finished generating all transactions.");
    endtask

endclass