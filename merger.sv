module merger (
    input  logic       clk,
    input  logic       rst,
    input  logic       a_valid,
    input  logic [7:0] a_data,
    output logic       a_ready,
    input  logic       b_valid,
    input  logic [7:0] b_data,
    output logic       b_ready,
    output logic       o_valid,
    output logic [7:0] o_data,
    input  logic       o_ready
);

  logic       pick_a;
  logic       valid;
  logic [7:0] data;

  // Επιλογή του μικρότερου στοιχείου (προτεραιότητα στην A σε ισότητα)
  always_comb begin
    pick_a = 1'b0;
    valid = 1'b0;
    data  = 8'd0;

     case ({a_valid, b_valid})
     //και οι δυο εχουν εγκυρα στοιχεια
      2'b11: begin
        valid = 1'b1;
        if (a_data <= b_data) begin
          pick_a    = 1'b1;
          data = a_data;
        end else begin
          pick_a    = 1'b0;
          data = b_data;
        end
      end
     
     //μονο ο Α εχει εγκυρα στοιχεια 
      2'b10: begin
        valid = 1'b1;
        pick_a     = 1'b1;
        data  = a_data;
      end
     //Μονο ο Β εχει εγκυρα στοιχεια
      2'b01: begin
        valid = 1'b1;
        pick_a     = 1'b0;
        data  = b_data;
      end
    //Κανενας δεν εχει εγκυρα στοιχεια
      2'b00: begin
        valid = 1'b0;
        data  = 8'd0;
      end
    endcase

    // Pop από την επιλεγμένη είσοδο μόνο όταν μπορεί να προωθηθεί δεδομένο
    a_ready = 1'b0;
    b_ready = 1'b0;
    if (valid && (!o_valid || o_ready)) begin
      if (pick_a)
        a_ready = 1'b1;
      else
        b_ready = 1'b1;
    end
  end

  // ενημέρωση της εξόδου o_valid / o_data
  always_ff @(posedge clk) begin
    if (rst) begin
      o_valid <= 1'b0;
      o_data  <= 8'd0;
    end else if (!o_valid || o_ready) begin
      o_valid <= valid;
      o_data  <= data;
    end
  end

endmodule