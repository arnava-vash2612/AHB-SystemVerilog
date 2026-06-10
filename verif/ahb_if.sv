interface ahb_if(input logic HCLK, input logic HRESETn);
    
    // AHB Bus Signals (Connecting Master to Slave)
    logic [31:0] HADDR;
    logic        HWRITE;
    logic [2:0]  HSIZE;
    logic [2:0]  HBURST;
    logic [1:0]  HTRANS;
    logic [31:0] HWDATA;
    logic        HREADY;
    logic [1:0]  HRESP;
    logic [31:0] HRDATA;

    // User Control Signals (Connecting Testbench to Master FIFO)
    logic [31:0] data_top;
    logic        write_top;
    logic        enb;
    logic [31:0] addr_top;
    logic        wrap_enb;
    logic        fifo_empty;

endinterface