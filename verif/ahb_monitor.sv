class ahb_monitor;

    // The physical wires to watch
    virtual ahb_if vif;
    
    // A NEW Mailbox: From the Inspector to the Manager
    mailbox #(ahb_transaction) mon2scb;

    function new(virtual ahb_if v, mailbox #(ahb_transaction) m2s);
        this.vif = v;
        this.mon2scb = m2s;
    endfunction

    task run();
        $display("[MONITOR] Inspector is watching the AHB bus...");
        
        forever begin
            ahb_transaction tx = new(); // Create a blank clipboard
            
            // Wait for a clock edge
            @(posedge vif.HCLK);
            
            // The Inspector only writes things down if a valid transfer is happening
            // (HTRANS is NONSEQ or SEQ, and the Slave says it is READY)
            if (vif.HREADY && (vif.HTRANS == 2'b10 || vif.HTRANS == 2'b11)) begin
                
                // Record the address and write command
                tx.start_address = vif.HADDR;
                tx.is_write = vif.HWRITE;
                
                // Because of the AHB 1-cycle pipeline, the data for THIS address 
                // won't appear until the NEXT clock cycle. So, we wait:
                @(posedge vif.HCLK);
                
                // Now capture the data
                tx.payload_data[0] = vif.HWDATA; 
                
                // Send the completed report to the Manager's desk
                mon2scb.put(tx);
                
                $display("[MONITOR] Captured transfer at Address 0x%0h", tx.start_address);
            end
        end
    endtask

endclass