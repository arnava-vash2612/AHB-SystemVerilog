// ============================================================================
// File Name: ahb_driver.sv
// Description: The "Chef". Receives software transactions from the Generator
//              and drives them onto the physical hardware pins.
// ============================================================================
class ahb_driver;

    // The virtual interface to touch the physical hardware
    virtual ahb_if vif;
    
    // The mailbox and event to talk to the Generator
    mailbox #(ahb_transaction) gen2drv;
    event drv_done;

    function new(virtual ahb_if v, mailbox #(ahb_transaction) g2d, event done);
        this.vif = v;
        this.gen2drv = g2d;
        this.drv_done = done;
    endfunction

    task run();
        $display("[DRIVER] Started waiting for transactions...");
        
        forever begin
            ahb_transaction tx;
            
            // Wait for a new order from the Generator
            gen2drv.get(tx);
            
            // FIXED: Wait for the NEGATIVE clock edge so we don't race the RTL
            @(negedge vif.HCLK);
            
            // Drive the configuration signals to the Master's FIFO
            vif.addr_top = tx.start_address;
            vif.write_top = tx.is_write;
            vif.wrap_enb = tx.is_wrap;

            // Push the 4 payload data words into the Master's FIFO one by one
            foreach (tx.payload_data[i]) begin
                vif.enb = 1'b1;
                vif.data_top = tx.payload_data[i];
                @(negedge vif.HCLK); // FIXED: Use negative edge for data pushes
            end

            // Stop pushing data
            vif.enb = 1'b0;
            
            // FIXED: Safe wait loop to prevent simulator event-queue from freezing.
            // Wait until the Master finishes sending all data across the AHB bus.
            while (vif.fifo_empty == 1'b0) begin
                @(posedge vif.HCLK);
            end
            
            // Wait a couple of extra cycles for the final transaction to settle
            repeat(2) @(posedge vif.HCLK); 

            // Ring the bell to tell the Generator we are ready for the next order
            -> drv_done;
        end
    endtask

endclass