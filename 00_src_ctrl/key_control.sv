module key_control (
    input  logic        i_clk      ,
    input  logic        i_rst_n    ,
    input  logic        i_key      ,
    input  logic        i_inc_down ,
    output logic [9:0]  o_count
);

    logic key_signal;

    BTN_detect_edge key_sig (
        .i_clk       (i_clk),
        .i_rst_n     (i_rst_n),
        .i_pos_edge  (1'b0),
        .i_signal    (i_key),
        .o_signal    (key_signal)    
    );

    reg_count reg_counting (
        .i_clk      (i_clk),
        .i_rst_n    (i_rst_n),
        .i_inc_down (i_inc_down), // 1 = + , 0 = -
        .i_kick     (key_signal),
        .o_count    (o_count)
    );


endmodule