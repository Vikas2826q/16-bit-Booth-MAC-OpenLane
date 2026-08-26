module test_MACunit();
  // 1. Declare inputs as signed reg and outputs as signed wire
  reg signed [15:0] A, B;
  reg clk, rst_n, clr, en;
  wire signed [39:0] Accumulator;
  
  integer i;
  
  // GSelf checking variables
  reg signed [31:0] expected_product;
  reg signed [39:0] expected_accumulator;
  
  // 2. Instantiate UUT with explicit named port connections (and mapped Accumulator!)
  MAC_unit uut (
    .A(A), 
    .B(B), 
    .clk(clk), 
    .rst_n(rst_n), 
    .clr(clr), 
    .en(en), 
    .Accumulator(Accumulator)
  );
  
  // 3. Clock Generator (10ns period)
  initial clk = 1'b0;
  always #12.5 clk = ~clk;
  
  // 4. Main Automated Testing Loop
  initial begin
    rst_n = 1'b0;
    clr   = 1'b0;
    en    = 1'b0;
    A     = 16'b0;
    B     = 16'b0;
    expected_accumulator = 40'b0;
    
    // Hold hard system reset for 2 clock cycles, then release and then the enable and for loop will be excuted so we will not loose any random values generated.
    #20 
    
    // Turn on the MAC unit enable line
    @(negedge clk);
    rst_n = 1'b1;
    en = 1'b1;
    
    $display("--- Starting 256 Random Self-Checking Cycles ---");
    
    for(i = 0; i < 256; i = i + 1) begin 
      // Apply new randomized data inputs strictly on the negative edge of the clock
      @(negedge clk);
      A = $random % 32768;
      B = $random % 32768;
      
      // Calculate what the hardware SHOULD output on the upcoming rising clock edge
      expected_product     = A * B;
      expected_accumulator = expected_accumulator + expected_product;
      
      // Wait for the rising edge to let the physical hardware register latch the data
      @(posedge clk);
      
      // Small #1 delay to allow hardware outputs to stabilize before the check statement evaluates
      #1; 
      
      // Self-checking assertion check
      if (Accumulator !== expected_accumulator) begin
        $display("ERROR at cycle %0d! A=%d B=%d | Expected Accumulator=%d, Got Hardware Accumulator=%d", 
                 i, A, B, expected_accumulator, Accumulator);
        $finish; // Stop simulation immediately on failure
      end
    end
    
    $display("SUCCESS: All 256 random vector products accumulated perfectly without a single mismatch!");
    
    // --- Test Soft Clear Behavioral Mechanism ---
    @(negedge clk);
    clr = 1'b1;
    expected_accumulator = 40'b0; // Reset shadow block tracking
    
    @(posedge clk);
    #1;
    if (Accumulator === 40'b0) begin
      $display("SUCCESS: Runtime soft clear verification complete.");
    end else begin
      $display("ERROR: Accumulator failed to clear! Got %d", Accumulator);
    end
    
    $finish;
  end
  
  // 5. Active Monitor Console Logs
  initial begin 
    $monitor("Time=%0dns | A=%d, B=%d | Accumulator=%d", $time, A, B, Accumulator);
  end
  
  initial begin 
    $dumpfile("test.vcd");
    $dumpvars(0,test_MACunit);
  end
  
endmodule

//The simulation window that is the overall clock cycle used in this test is 260 clock cycles. 2 clock cycles for reset and 256 for different inputs in for loop.At last 2 clcok cycle to verify the soft clear. Max Positive Value = 40'h7F_FFFF_FFFF.
