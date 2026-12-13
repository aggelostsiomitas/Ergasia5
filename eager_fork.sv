module eager_fork (
    input logic clk,rst,
    input logic in_valid, 
    input logic [7:0] in_data,
    output logic in_ready ,
    output logic out0_valid, 
    output logic [7:0] out0_data,
    input logic out0_ready,
    output logic out1_valid, 
    output logic [7:0] out1_data,
    input logic out1_ready
);
    
typedef enum logic[1:0]{S0,S1,S2} state_t;

state_t state_q,state_d;
logic [7:0] data_q,data_d;

logic cond1,cond2;
assign cond1=out0_valid&&out0_ready;    //πρωτη συναθηκη
assign cond2=out1_valid&&out1_ready;    //δευτερη συναθηκη

always_comb begin 
    state_d=state_q;    
    data_d=data_q;
    out0_valid=1'b0;
    out1_valid=1'b0;
    out0_data=data_q;
    out1_data=data_q;
    in_ready=1'b0;

    case (state_q)
        // καμία έξοδος δεν έχει παάρει στοιχεία
        S0: begin
            out0_valid=in_valid;
            out1_valid=in_valid;
            out0_data=in_data;
            out1_data=in_data;

            in_ready=in_valid && out0_ready && out1_ready;

            if(in_valid &&!(out0_ready &&out1_ready)) begin
                data_d=in_data;
                if(out0_ready) begin
                    state_d=S1;
                end else if (out1_ready) begin
                    state_d=S2;
                end
                end
            end
        //Μόνο η έξοδος 0 έχει παάρει στοιχείο
        S1:begin
            out0_valid=1'b0;
            out1_valid=1'b1;
            out0_data=data_q;
            out1_data=data_q;

            if(out1_ready) begin
                state_d=S0;
            end
        end
         //Μόνο η έξοδος 1 έχει παάρει στοιχείο
        S2: begin
            out0_valid=1'b1;
            out1_valid=1'b0;
            out0_data=data_q;
            out1_data=data_q;

            if(out0_ready) begin
                state_d=S0;
            end
        end
        default:state_d=S0;
    endcase 
end

always_ff @(posedge clk) begin
    if(rst) begin
        state_q<=S0;
        data_q<=8'b00000000;
    end else begin
        state_q<=state_d;
        data_q<=data_d;
    end
end
endmodule

