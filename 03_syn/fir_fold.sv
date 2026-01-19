module fir_fold #(
    parameter FIR_LENGTH = 51,
    parameter DATA_WIDTH = 24,
    parameter COEF_WIDTH = 24,
    //parameter COEFF_LINK = "../04_fir_cof/lowpass_250.txt"
    parameter COEFF_LINK  = "E:/virtual_machine/coff.hex"
)(
    input  logic                             i_clk    ,
    input  logic                             i_rst_n  ,
    input  logic                             i_clk_fir,
    input  logic signed [  DATA_WIDTH - 1:0] i_data   ,
    output logic signed [  DATA_WIDTH - 1:0] o_data
);

    localparam ORDER     = FIR_LENGTH - 1;
    localparam REG_WIDTH = DATA_WIDTH + COEF_WIDTH;

    logic signed [COEF_WIDTH - 1:0] coeffs [ORDER - 0:0];
    initial $readmemh(COEFF_LINK,coeffs);

    logic signed [COEF_WIDTH - 1:0] coeffs_order [FIR_LENGTH:0];
    assign coeffs_order[ORDER - 0:0] = coeffs[ORDER -  0:0];
    assign coeffs_order[FIR_LENGTH] = '0                  ;

    logic signed [ORDER:0][DATA_WIDTH - 1:0] shift_reg_data;
    logic signed [FIR_LENGTH:0][DATA_WIDTH - 1:0] shift_reg;

    assign shift_reg[ORDER:0]    = shift_reg_data;
    assign shift_reg[FIR_LENGTH] = '0            ;
	 
	 logic signed [COEF_WIDTH + DATA_WIDTH - 1:0] data;

    shift_reg_linear #(
        .WIDTH(DATA_WIDTH),
        .DEPTH(FIR_LENGTH)
    ) shift_reg_dat (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_en(i_clk_fir),
        .i_d_data(i_data),
        .o_reg_data(shift_reg_data)
    );

    logic [$clog2(FIR_LENGTH) - 1:0] reg_counter, next_counter;
    logic count_done_n;

    always_ff @(posedge i_clk, negedge i_rst_n) begin
        if(~i_rst_n) reg_counter <= '0          ;
        else         reg_counter <= next_counter;
    end 

    assign count_done_n = (reg_counter != FIR_LENGTH);
    assign next_counter = i_clk_fir ? '0 : (count_done_n ? reg_counter + 1'b1 : reg_counter);

    multiply_accumulate #(
        .WIDTHA(DATA_WIDTH),
        .WIDTHB(COEF_WIDTH)
    ) mac (
        .i_clk  (i_clk),
        .i_rst_n(i_rst_n),
        .i_en   (count_done_n),
        .i_clr  (i_clk_fir),
        .i_a    (shift_reg[reg_counter]),
        .i_b    (coeffs_order[reg_counter]),
        .o_data (data)
    );
	 
	 assign o_data = data[REG_WIDTH - 1:COEF_WIDTH];

endmodule

module shift_reg_linear #(
    parameter WIDTH = 24,
    parameter DEPTH = 24
)(
    input  logic                                   i_clk     ,
    input  logic                                   i_rst_n   ,
    input  logic                                   i_en      ,
    input  logic signed              [WIDTH - 1:0] i_d_data  ,
    output logic signed [DEPTH - 1:0][WIDTH - 1:0] o_reg_data
);

    logic signed [DEPTH:0][WIDTH - 1:0] q_reg;

    assign q_reg[0] = i_d_data;

    genvar i;
    generate

        for(i = 1; i < DEPTH + 1; i++) begin : gen_d_ff_array
            d_ff_array #(
                .WIDTH(WIDTH)
            ) d_ff_gen (
                .i_clk  (i_clk)       ,
                .i_rst_n(i_rst_n)     ,
                .i_en   (i_en)        ,
                .i_d    (q_reg[i - 1]),
                .o_q    (q_reg[i])
            );
        end

        assign o_reg_data = q_reg[DEPTH:1];
    endgenerate

endmodule

module d_ff_array #(
    parameter WIDTH = 1
)(      
    input  logic                      i_clk  ,
    input  logic                      i_rst_n,
    input  logic                      i_en   ,
    input  logic signed [WIDTH - 1:0] i_d    ,
    output logic signed [WIDTH - 1:0] o_q
);

    always_ff @(posedge i_clk, negedge i_rst_n) begin
        if(~i_rst_n)  o_q <=  '0;
        else if(i_en) o_q <= i_d;
    end

endmodule

module multiply_accumulate #(
    parameter WIDTHA = 8,
    parameter WIDTHB = 8
)(
    input  logic                                i_clk  ,
    input  logic                                i_rst_n,
    input  logic                                i_en   ,
    input  logic                                i_clr  ,
    input  logic signed [WIDTHA          - 1:0] i_a    ,
    input  logic signed [WIDTHB          - 1:0] i_b    ,
    output logic signed [WIDTHA + WIDTHB - 1:0] o_data 
);

    always_ff @(posedge i_clk, negedge i_rst_n) begin
        if(~i_rst_n)   o_data <=  '0;
        else if(i_clr) o_data <=  '0;
        else if(i_en)  o_data <= (i_a * i_b) + o_data;
    end

endmodule



