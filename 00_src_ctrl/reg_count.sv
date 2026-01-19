module reg_count (
    input  logic       i_clk      ,
    input  logic       i_rst_n    ,
    input  logic       i_inc_down , // 1 = + , 0 = -
    input  logic       i_kick     ,
    output logic [9:0] o_count
);

    always_ff @(posedge i_clk, negedge i_rst_n) begin
        if(~i_rst_n)        o_count <=  10'd1;
        else if(i_kick) begin
            if(i_inc_down) begin
                o_count <= (o_count == 10'd1023) ? o_count : o_count + 1'b1;
            end
            else begin
                o_count <= (o_count == 10'd1) ? o_count : o_count - 1'b1;
            end
        end
    end

endmodule