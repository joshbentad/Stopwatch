
module stopwatch_tb;
    reg clk;
    reg btnRst;
    reg btnStartPause;
    wire [6:0] seg;
    wire dp;
    wire [7:0] an;

    stopwatch_top uut (
        .clk(clk),
        .btnRst(btnRst),
        .btnStartPause(btnStartPause),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

    always #5 clk = ~clk; // 100 MHz clock

    initial begin
        clk = 0;
        btnRst = 1;
        btnStartPause = 0;

        #50;
        btnRst = 0; // Release reset

        #100;
        btnStartPause = 1; // Start stopwatch
        #50;
        btnStartPause = 0;

        #200000;
        btnStartPause = 1; // Pause stopwatch
        #50;
        btnStartPause = 0;

        #100000;
        btnStartPause = 1; // Continue stopwatch
        #50;
        btnStartPause = 0;

        #200000;
        $finish;
    end
endmodule
