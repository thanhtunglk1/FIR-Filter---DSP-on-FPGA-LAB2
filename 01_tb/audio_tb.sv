module audio_tb ();

    logic i_clk, i_rst_n;

    always #5 i_clk = ~i_clk; 

    logic signed [47:0] data           ;
    logic signed [23:0] filting_fold, filting_sym;

    logic signed [23:0] wave_out, data_in;

    logic [$clog2(722399) - 1:0] count_reg;

    integer file_wave, file_filter;  // file handle

    parameter COF_PATH   = "../04_cof/low_6k.txt";
    parameter FIR_LENGTH = 111;

    single_port_ram #(
        .DATA_WIDTH (24), 
        .ADDR_WIDTH ($clog2(722399)),
    	.HEX_LINK	("../99_doc/audio_samp_hex.txt")
    ) audio_rom (
        .i_clk      (i_clk),
        .i_wren     (1'b0),
        .i_addr     (count_reg),
        .i_st_data  ('0),
        .o_ld_data  (wave_out)
    );

    fir_sym_trans #( 
        .FIR_LENGTH(FIR_LENGTH) ,
        .DATA_WIDTH(24)         ,
        .COEF_WIDTH(24)         ,
        .COEFF_LINK(COF_PATH)
    ) lowpass_filter_fir (
        .i_clk(i_clk)           ,
        .i_rst_n(i_rst_n)       ,
        .i_clk_fir(1'b1)   ,
        .i_data(data_in)    ,
        .o_data(filting_sym) 
    );

    initial begin 
        $shm_open("waves.shm")  ;
        $shm_probe("ASM")       ;
    end

    assign data_in = (count_reg > 20'd722399) ? 24'b0 : wave_out;

    always_ff @(posedge i_clk) begin
        $fwrite(file_wave, "%06h\n", filting_sym);
    end

    initial begin
        i_clk       = 1'b0;
        i_rst_n     = 1'b0;
        #10
        i_rst_n     = 1'b1;

        wait(count_reg >= (20'd113));
        file_wave   = $fopen("../99_doc/audio_filter.txt", "w");
        wait(count_reg >= (20'd722513));
 
        $fclose(file_wave);
        $finish;
    end

    always_ff @(posedge i_clk, negedge i_rst_n) begin
        if(~i_rst_n) count_reg <= '0;
        else         count_reg <= count_reg + 1;
    end

endmodule