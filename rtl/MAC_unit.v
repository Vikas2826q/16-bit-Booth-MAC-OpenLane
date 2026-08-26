// Code your design here
// Code your design here
//Preprocessing and grouping unit
module Pre_processing(input [15:0]B, output[2:0]group0,group1,group2,group3,group4,group5,group6,group7);

//Padding the Mulitplier B. If B is 4 bits then we need 5 bit number with LSB=0 for grouping. MSb should be added with sign extension and LSB should be 0. 
  wire [17:0]B_padded;
  assign B_padded[0]=1'b0;     
  assign B_padded[16:1]=B[15:0];
  assign B_padded[17]=B[15];
//only 2 group needed has we are designing for 4 bits now, N/2-2. So only 2 partial products.
  
  assign group0=B_padded[2:0];
  assign group1=B_padded[4:2]; 
  assign group2=B_padded[6:4];
  assign group3=B_padded[8:6]; 
  assign group4=B_padded[10:8];
  assign group5=B_padded[12:10]; 
  assign group6=B_padded[14:12];
  assign group7=B_padded[16:14]; 
  
endmodule 

//we need to encode the group into the required operation. 
module Booth_encoder(input [2:0] group, output reg sel_0, sel_1A, sel_2A, sel_neg);
  
  always @(*) begin
    sel_0   = 1'b0;
    sel_1A  = 1'b0;
    sel_2A  = 1'b0;
    sel_neg = 1'b0;

    case(group)
      3'b000: sel_0   = 1'b1;
      3'b001: sel_1A  = 1'b1;
      3'b010: sel_1A  = 1'b1;
      3'b011: sel_2A  = 1'b1;
      3'b100: begin sel_2A = 1'b1; sel_neg = 1'b1; end // -2A
      3'b101: begin sel_1A = 1'b1; sel_neg = 1'b1; end // -1A
      3'b110: begin sel_1A = 1'b1; sel_neg = 1'b1; end // -1A
      3'b111: sel_0   = 1'b1;
      default: sel_0  = 1'b1; 
    endcase
  end

endmodule

//This module is used to provide the Multplicand value has a parial product from the encoded select signals.
module mux(input [15:0]A, input sel_0, sel_1A, sel_2A, sel_neg, output [17:0]A_out);
  reg [17:0]mux_out;
  
  always @(*) begin
    if(sel_0) begin
      mux_out=18'b0;
    end
    else if (sel_1A) begin 
      mux_out={A[15],A[15],A};  
      //mux_out is 18 bits and A is 16 bits so we need to map it correctly.
    end
    else begin 
      mux_out={A[15],A,1'b0};
    end
  end
  
  assign A_out=sel_neg? ~mux_out:mux_out; 
  
  //This provides the flipping of bits but for 2's com we need to still add 1. Remember it.
  
endmodule


//The final combine module of all the blocks and adder execution: The Booth multiplier.
module Booth_multiplier_16bit(input [15:0]A, input [15:0]B, output [31:0] Product);
  wire [2:0] g0,g1,g2,g3,g4,g5,g6,g7;
  wire [7:0] sel_0, sel_1A, sel_2A, sel_neg;
  wire [17:0] A_out1,A_out2,A_out3,A_out4, A_out5,A_out6,A_out7,A_out8;

  
  Pre_processing in1(.B(B), .group0(g0),.group1(g1),.group2(g2),.group3(g3),.group4(g4),.group5(g5),.group6(g6),.group7(g7));
  
  //Encoder instantiation. i.e Partial product signal generation(Booth encoder)
  
  Booth_encoder encoder1(.group(g0), .sel_0(sel_0[0]), .sel_1A(sel_1A[0]),.sel_2A(sel_2A[0]), .sel_neg(sel_neg[0])); //1
  Booth_encoder encoder2(.group(g1), .sel_0(sel_0[1]), .sel_1A(sel_1A[1]),.sel_2A(sel_2A[1]), .sel_neg(sel_neg[1])); //2
  Booth_encoder encoder3(.group(g2), .sel_0(sel_0[2]), .sel_1A(sel_1A[2]),.sel_2A(sel_2A[2]), .sel_neg(sel_neg[2])); //3
  Booth_encoder encoder4(.group(g3), .sel_0(sel_0[3]), .sel_1A(sel_1A[3]),.sel_2A(sel_2A[3]), .sel_neg(sel_neg[3])); //4
  Booth_encoder encoder5(.group(g4), .sel_0(sel_0[4]), .sel_1A(sel_1A[4]),.sel_2A(sel_2A[4]), .sel_neg(sel_neg[4])); //5
  Booth_encoder encoder6(.group(g5), .sel_0(sel_0[5]), .sel_1A(sel_1A[5]),.sel_2A(sel_2A[5]), .sel_neg(sel_neg[5])); //6
  Booth_encoder encoder7(.group(g6), .sel_0(sel_0[6]), .sel_1A(sel_1A[6]),.sel_2A(sel_2A[6]), .sel_neg(sel_neg[6])); //7
  Booth_encoder encoder8(.group(g7), .sel_0(sel_0[7]), .sel_1A(sel_1A[7]),.sel_2A(sel_2A[7]), .sel_neg(sel_neg[7])); //8
  
  
  //Mux instantiation. PP selection in MUX.
  
  mux m1(.A(A),.sel_0(sel_0[0]),.sel_1A(sel_1A[0]),.sel_2A(sel_2A[0]),.sel_neg(sel_neg[0]),.A_out(A_out1));
  mux m2(.A(A),.sel_0(sel_0[1]),.sel_1A(sel_1A[1]),.sel_2A(sel_2A[1]),.sel_neg(sel_neg[1]),.A_out(A_out2));
  mux m3(.A(A),.sel_0(sel_0[2]),.sel_1A(sel_1A[2]),.sel_2A(sel_2A[2]),.sel_neg(sel_neg[2]),.A_out(A_out3));
  mux m4(.A(A),.sel_0(sel_0[3]),.sel_1A(sel_1A[3]),.sel_2A(sel_2A[3]),.sel_neg(sel_neg[3]),.A_out(A_out4));
  mux m5(.A(A),.sel_0(sel_0[4]),.sel_1A(sel_1A[4]),.sel_2A(sel_2A[4]),.sel_neg(sel_neg[4]),.A_out(A_out5));
  mux m6(.A(A),.sel_0(sel_0[5]),.sel_1A(sel_1A[5]),.sel_2A(sel_2A[5]),.sel_neg(sel_neg[5]),.A_out(A_out6));
  mux m7(.A(A),.sel_0(sel_0[6]),.sel_1A(sel_1A[6]),.sel_2A(sel_2A[6]),.sel_neg(sel_neg[6]),.A_out(A_out7));
  mux m8(.A(A),.sel_0(sel_0[7]),.sel_1A(sel_1A[7]),.sel_2A(sel_2A[7]),.sel_neg(sel_neg[7]),.A_out(A_out8));
  
  //Adder : forcing the compiler to arrange the physical hardware gates in a perfectly balanced parallel structure.
  wire [31:0] level_10={{14{A_out1[17]}},A_out1}+{{12{A_out2[17]}},A_out2,2'b0};
  wire [31:0] level_11={{10{A_out3[17]}},A_out3,4'b0}+{{8{A_out4[17]}},A_out4,6'b0};
  wire [31:0] level_12={{6{A_out5[17]}},A_out5,8'b0}+{{4{A_out6[17]}},A_out6,10'b0};
  wire [31:0] level_13={{2{A_out7[17]}},A_out7,12'b0}+{{2{A_out8[17]}},A_out8,14'b0}; //The A_out8 is splited like the above because to ensure exactly 32 bits total width: 2 bits of sign extension plus 16 bits of actual data plus 14 bits of zero shifting.- This is negelcted**
  
  //We need to add the 1 for Sel_neg signal, so we need that correction to be added.
  
  wire [31:0] correction=sel_neg[0]+(sel_neg[1]<<2)+(sel_neg[2]<<4)+(sel_neg[3]<<6)+(sel_neg[4]<<8)+(sel_neg[5]<<10)+(sel_neg[6]<<12)+(sel_neg[7]<<14);
  
  wire [31:0] level_21=level_10+level_11;
  wire [31:0] level_22=level_12+level_13;
  
  assign Product = level_21+level_22+correction;
  
endmodule 

//Final MAC unit 
module MAC_unit(input [15:0]A,B, input clk,rst_n,clr,en, output reg [39:0]Accumulator);
  
  wire [31:0]multiplier_product;  
  
  Booth_multiplier_16bit in1(A,B,multiplier_product);
  
  wire[39:0] Extended_product= {{8{multiplier_product[31]}}, multiplier_product};
  
  always@(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      Accumulator<=40'b0;
    end else if (clr) begin 
      Accumulator<=40'b0;
    end else if (en) begin    
// enable is used has a application of clock gating to avoid uneccesary switching. For low power consumption(Dynamic power.
      Accumulator<=Accumulator+Extended_product;
    end
  end
  
endmodule 
