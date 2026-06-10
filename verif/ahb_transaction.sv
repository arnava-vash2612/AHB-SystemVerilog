class ahb_transaction;

    // Randomized Data Properties
    rand bit [31:0] start_address;
    rand bit        is_write;
    rand bit        is_wrap;
    rand bit [31:0] payload_data [4]; 

    // Randomization Constraints
    
    // Address must be aligned to 4-byte boundaries for 32-bit data (0x0, 0x4, 0x8, 0xC)
    constraint c_addr_aligned {
        start_address % 4 == 0;
    }

    // Keep the address within the 256-word memory limit of the Slave (0x0 to 0x3FC)
    constraint c_addr_range {
        start_address < 32'h0000_03FC;
    }

    // Utility function to print transaction details to the console
    function void display(string name = "Transaction");
        $display("-----------------------------------------");
        $display("[%s]", name);
        $display(" Address: 0x%0h | Write: %0b | Wrap: %0b", start_address, is_write, is_wrap);
        if (is_write) begin
            $display(" Data[0]: 0x%0h, Data[1]: 0x%0h", payload_data[0], payload_data[1]);
            $display(" Data[2]: 0x%0h, Data[3]: 0x%0h", payload_data[2], payload_data[3]);
        end
        $display("-----------------------------------------");
    endfunction

endclass