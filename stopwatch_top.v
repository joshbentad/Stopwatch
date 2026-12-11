`timescale 1ns / 1ps
module stopwatch_top (
    input wire clk,              // 100 MHz board clock
    input wire btnRst,           
    input wire btnStartPause,    
    output wire [6:0] seg,       
    output wire dp,              
    output wire [7:0] an         
);

    wire reset_n = btnRst;      
    wire clk_100hz;
    wire running;
    wire btn_debounced;
    
    
    wire [3:0] ff_lsd, ff_msd;
    wire [3:0] ss_lsd, ss_msd;
    wire [3:0] mm_lsd, mm_msd;

   
    wire ff_lsd_carry, ff_msd_carry;
    wire ss_lsd_carry, ss_msd_carry;
    wire mm_lsd_carry;

    
    button u_button (
        .clk(clk),
        .in(btnStartPause),
        .out(btn_debounced)
    );

   
    reg running_reg;
    reg btn_prev;
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            running_reg <= 1'b0;
            btn_prev <= 1'b0;
        end else begin
            btn_prev <= btn_debounced;
            if (btn_debounced && !btn_prev)
                running_reg <= ~running_reg;
        end
    end
    assign running = running_reg;

    // 2. 100 Hz Timer using timer_input starter module
    timer_input #(
        .BITS(20)
    ) u_timer (
        .clk(clk),
        .reset_n(reset_n),
        .enable(running),
        .FINAL_VALUE(20'd999999),
        .done(clk_100hz)
    );

    // 3. Hundredths - LSD (0 to 9)
    mod_counter_parameter #(
        .FINAL_VALUE(4'd9)
    ) u_ff_lsd (
        .clk(clk),
        .reset_n(reset_n),
        .enable(clk_100hz && running),
        .Q(ff_lsd),
        .done(ff_lsd_carry)
    );

    // 4. Hundredths - MSD (0 to 9)
    mod_counter_parameter #(
        .FINAL_VALUE(4'd9)
    ) u_ff_msd (
        .clk(clk),
        .reset_n(reset_n),
        .enable(ff_lsd_carry && clk_100hz && running),
        .Q(ff_msd),
        .done(ff_msd_carry)
    );

    // 5. Seconds - LSD (0 to 9)
    mod_counter_parameter #(
        .FINAL_VALUE(4'd9)
    ) u_ss_lsd (
        .clk(clk),
        .reset_n(reset_n),
        .enable(ff_msd_carry && ff_lsd_carry && clk_100hz && running),
        .Q(ss_lsd),
        .done(ss_lsd_carry)
    );

    // 6. Seconds - MSD (0 to 5)
    mod_counter_parameter #(
        .FINAL_VALUE(4'd5)
    ) u_ss_msd (
        .clk(clk),
        .reset_n(reset_n),
        .enable(ss_lsd_carry && ff_msd_carry && ff_lsd_carry && clk_100hz && running),
        .Q(ss_msd),
        .done(ss_msd_carry)
    );

    // 7. Minutes - LSD (0 to 9)
    mod_counter_parameter #(
        .FINAL_VALUE(4'd9)
    ) u_mm_lsd (
        .clk(clk),
        .reset_n(reset_n),
        .enable(ss_msd_carry && ss_lsd_carry && ff_msd_carry && ff_lsd_carry && clk_100hz && running),
        .Q(mm_lsd),
        .done(mm_lsd_carry)
    );

    // 8. Minutes - MSD (0 to 5)
    mod_counter_parameter #(
        .FINAL_VALUE(4'd5)
    ) u_mm_msd (
        .clk(clk),
        .reset_n(reset_n),
        .enable(mm_lsd_carry && ss_msd_carry && ss_lsd_carry && ff_msd_carry && ff_lsd_carry && clk_100hz && running),
        .Q(mm_msd),
        .done()
    );

 sev_seg_disp u_display (
    .clk(clk),
    .reset(~reset_n), // Invert active-low reset_n to active-high reset for display
    .mm_msd(mm_msd),
    .mm_lsd(mm_lsd),
    .ss_msd(ss_msd),
    .ss_lsd(ss_lsd),
    .ff_msd(ff_msd),
    .ff_lsd(ff_lsd),
    .seg(seg),
    .dp(dp),
    .an(an)
);

endmodule