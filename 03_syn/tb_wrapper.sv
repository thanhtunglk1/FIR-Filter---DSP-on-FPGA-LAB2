module tb_wrapper;

    // ================================
    // Tín hiệu kết nối tới DUT
    // ================================
    logic CLOCK_50;
    logic [9:0] SW;
    logic [3:0] KEY;
    wire  [9:0] LEDR;

    // I2C
    tri   FPGA_I2C_SDAT;   // inout => để thả nổi (tri)
    wire  FPGA_I2C_SCLK;

    // Audio codec
    wire  AUD_XCK;
    wire  AUD_BCLK;
    logic AUD_ADCDAT;
    wire  AUD_ADCLRCK;
    wire  AUD_DACDAT;
    wire  AUD_DACLRCK;

    // ================================
    // Khởi tạo DUT
    // ================================
    wrapper #(
        .COEFF_LINK("E:/virtual_machine/coff.txt")
    ) dut (
        .CLOCK_50       (CLOCK_50),
        .SW             (SW),
        .KEY            (KEY),
        .LEDR           (LEDR),
        .FPGA_I2C_SDAT  (FPGA_I2C_SDAT),
        .FPGA_I2C_SCLK  (FPGA_I2C_SCLK),
        .AUD_XCK        (AUD_XCK),
        .AUD_BCLK       (AUD_BCLK),
        .AUD_ADCDAT     (AUD_ADCDAT),
        .AUD_ADCLRCK    (AUD_ADCLRCK),
        .AUD_DACDAT     (AUD_DACDAT),
        .AUD_DACLRCK    (AUD_DACLRCK)
    );

    // ================================
    // Sinh clock 50 MHz (20 ns chu kỳ)
    // ================================
    initial CLOCK_50 = 0;
    always #10 CLOCK_50 = ~CLOCK_50;

    // ================================
    // Kích hoạt tín hiệu điều khiển
    // ================================
    initial begin
        // Mặc định
        SW = 10'b0;
        KEY = 4'b0;
        AUD_ADCDAT = 1'b0;

        // Thả nổi inout
        force FPGA_I2C_SDAT = 1'bz;

        // Reset (SW[9] = 0)
        SW[9] = 1'b0;
        #200;

        // Cho phép hoạt động (SW[9] = 1)
        SW[9] = 1'b1;
        #500000;

        $display("=== Simulation finished ===");
        $stop;
    end

endmodule
