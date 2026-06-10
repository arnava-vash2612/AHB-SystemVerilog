// ============================================================================
// File Name: ahb_scoreboard.sv
// Description: The "Manager". Checks observed hardware behavior against a 
//              perfect software reference model (expected_memory).
// ============================================================================
class ahb_scoreboard;

    // The mailbox to receive reports from the Inspector (Monitor)
    mailbox #(ahb_transaction) mon2scb;
    
    // The Perfect Ledger: A software copy of the 256-word hardware memory
    bit [31:0] expected_memory [0:255]; 

    function new(mailbox #(ahb_transaction) m2s);
        this.mon2scb = m2s;
        
        // Initialize the perfect ledger with all zeros
        foreach(expected_memory[i]) expected_memory[i] = 0;
    endfunction

    task run();
        $display("[SCOREBOARD] Manager is ready to check reports...");
        
        forever begin
            ahb_transaction tx;
            
            // FIXED: Strict simulators require variables to be declared at 
            // the very top of the block before any procedural code executes.
            int index; 
            
            // Wait for a report from the Monitor
            mon2scb.get(tx);
            
            // Calculate the memory array index (AHB is byte-addressable, so divide by 4)
            index = tx.start_address / 4; 

            if (tx.is_write) begin
                // If the Chef wrote data, update our perfect ledger
                expected_memory[index] = tx.payload_data[0];
            end else begin
                // If the Chef read data, check it against our perfect ledger
                if (tx.payload_data[0] == expected_memory[index]) begin
                    $display("[SCOREBOARD] READ PASS: Addr 0x%0h -> Exp 0x%0h, Got 0x%0h", 
                              tx.start_address, expected_memory[index], tx.payload_data[0]);
                end else begin
                    $error("[SCOREBOARD] READ FAIL! Addr 0x%0h -> Exp 0x%0h, Got 0x%0h", 
                            tx.start_address, expected_memory[index], tx.payload_data[0]);
                end
            end
        end
    endtask

endclass