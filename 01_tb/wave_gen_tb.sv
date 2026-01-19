module wave_gen_tb();

    parameter WIDTH = 24  ;
    parameter DEPTH = 1024;

    logic                              i_clk             ;
    logic                              i_rst_n           ;
    logic                              samp_tick         ;
    logic                              i_add_noise       ; // 0 - sóng thuần túy, 1 - sóng + nhiễu
    logic        [                2:0] i_sel_wave        ; // chọn loại sóng xuất
    logic        [$clog2(DEPTH) - 1:0] i_wave_phase_step ; // chỉnh bước nhảy của NCO của sóng - chỉnh tẩn số
    logic        [                2:0] i_sel_duty_cycle  ; // chọn duty cycle cho sóng vuông
    logic signed [                3:0] i_gain_wave       ; // lựa chọn độ lợi áp khôi phục của sóng
    logic                              i_lfsr_sin        ; // 0 - lfsr, 1 - hài bậc cao sóng sine
    logic        [$clog2(DEPTH) - 1:0] i_wave_sine_step  ; // chỉnh bước nhảy của NCO của nhiểu sin cao - chỉnh tẩn số
    logic signed [                3:0] i_gain_noise      ; // lựa chọn độ lợi áp khôi phục của nhiễu
    logic signed [WIDTH         - 1:0] o_wave_out        ;

    logic signed [47:0] data           ;
    logic signed [23:0] filting_fold, filting_sym;

    parameter COF_PATH   = "../04_cof/low_6k.txt";
    parameter FIR_LENGTH = 111;

    integer file_wave, file_filter;  // file handle
    
    codec_data dut_codec (
        .i_clk        (i_clk),  //12MHz - MCLK
        .i_rst_n      (i_rst_n),
        .i_config_done(1'b1),
        .i_p2s_in     (24'b0),
        .o_s2p_out    (),
        .o_bclk       (),
        .o_daclrck    (),
        .o_adclrck    (),
        .o_sample_tick(samp_tick),
        .i_adc_dat    (1'b0),
        .o_dac_dat    ()   
    );

    wave_gen #(
        .WIDTH(24  ),
        .DEPTH(1024)
    ) dut (
        .i_clk             (i_clk),
        .i_rst_n           (i_rst_n),
        .i_samp_tick       (samp_tick),
        .i_add_noise       (i_add_noise), // 0 - sóng thuần túy, 1 - sóng + nhiễu
        .i_sel_wave        (i_sel_wave), // chọn loại sóng xuất
        .i_wave_phase_step (i_wave_phase_step), // chỉnh bước nhảy của NCO của sóng - chỉnh tẩn số
        .i_sel_duty_cycle  (i_sel_duty_cycle), // chọn duty cycle cho sóng vuông
        .i_gain_wave       (i_gain_wave), // lựa chọn độ lợi áp khôi phục của sóng
        .i_lfsr_sin        (i_lfsr_sin), // 0 - lfsr, 1 - hài bậc cao sóng sine
        .i_wave_sine_step  (i_wave_sine_step), // chỉnh bước nhảy của NCO của nhiểu sin cao - chỉnh tẩn số
        .i_gain_noise      (i_gain_noise), // lựa chọn độ lợi áp khôi phục của nhiễu
        .o_wave_out        (o_wave_out) 
    );

    fir_fold #(
        .FIR_LENGTH(FIR_LENGTH),
        .DATA_WIDTH(24),
        .COEF_WIDTH(24),
        .COEFF_LINK(COF_PATH)
    ) fold (
        .i_clk    (i_clk),
        .i_rst_n  (i_rst_n),
        .i_clk_fir(samp_tick),
        .i_data   (o_wave_out),
        .o_data   (data)  
    );

    fir_sym_trans #( 
        .FIR_LENGTH(FIR_LENGTH) ,
        .DATA_WIDTH(24)         ,
        .COEF_WIDTH(24)         ,
        .COEFF_LINK(COF_PATH)
    ) lowpass_filter_fir (
        .i_clk(i_clk)           ,
        .i_rst_n(i_rst_n)       ,
        .i_clk_fir(samp_tick)   ,
        .i_data(o_wave_out)    ,
        .o_data(filting_sym) 
    );

    always #5 i_clk = ~i_clk;

    always_ff @(posedge samp_tick) begin
        filting_fold <= data[47:24];
        $fwrite(file_wave, "%06h\n", o_wave_out);
        $fwrite(file_filter, "%06h\n", filting_sym);
    end

    initial begin 
        $shm_open("waves.shm")  ;
        $shm_probe("ASM")       ;
    end

    initial begin
        file_wave   = $fopen("../01_tb/signal_in.txt", "w");
        file_filter = $fopen("../01_tb/signal_out.txt", "w");
        i_clk             =  1'b0;
        i_rst_n           =  1'b0;
        i_add_noise       =  1'b1;
        //i_add_noise       =  1'b0;
        //i_sel_wave        =  3'd4;
        i_sel_wave        = 3'd4;
        i_wave_phase_step = 10'd21;

        i_sel_duty_cycle  =  3'd4;

        i_gain_wave       =  4'd4;
        i_lfsr_sin        =  1'b0;
        i_wave_sine_step  = 10'd149;
        i_gain_noise      =  4'd2;

        #40
        i_rst_n           =  1'b1;

        

        #10000000
        $fclose(file_wave);
        $fclose(file_filter);
        $finish;
    end


endmodule
