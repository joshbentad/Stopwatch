`timescale 1ns / 1ps

module sev_seg_disp (
    input wire clk,             
    input wire reset,           
    input wire [3:0] mm_msd,     
    input wire [3:0] mm_lsd,     
    input wire [3:0] ss_msd,    
    input wire [3:0] ss_lsd,     
    input wire [3:0] ff_msd,     
    input wire [3:0] ff_lsd,     
    output reg [6:0] seg,       
    output reg dp,              
    output reg [7:0] an         
);

    reg [19:0] refresh_counter;
    always @(posedge clk or posedge reset) begin
        if (reset)
            refresh_counter <= 20'd0;
        else
            refresh_counter <= refresh_counter + 1;
    end

    wire [2:0] digit_sel = refresh_counter[19:17];
    reg [3:0] current_digit;
    reg current_dp;

    always @(*) begin
        an = 8'b11111111;
        current_dp = 1'b1; 
        
        case (digit_sel)
            3'd0: begin 
                an = 8'b11111110;
                current_digit = ff_lsd;
                current_dp = 1'b1;
            end
            3'd1: begin 
                an = 8'b11111101;
                current_digit = ff_msd;
                current_dp = 1'b1;
            end
            3'd2: begin 
                an = 8'b11111011;
                current_digit = ss_lsd;
                current_dp = 1'b0; // Decimal point between SS and FF
            end
            3'd3: begin 
                an = 8'b11110111;
                current_digit = ss_msd;
                current_dp = 1'b1;
            end
            3'd4: begin 
                an = 8'b11101111;
                current_digit = mm_lsd;
                current_dp = 1'b0; // Decimal point between MM and SS
            end
            3'd5: begin 
                an = 8'b11011111;
                current_digit = mm_msd;
                current_dp = 1'b1;
            end
            default: begin
                an = 8'b11111111;
                current_digit = 4'd0;
                current_dp = 1'b1;
            end
        endcase
    end

    always @(*) begin
        case (current_digit)
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
        dp = current_dp;
    end
endmodule
