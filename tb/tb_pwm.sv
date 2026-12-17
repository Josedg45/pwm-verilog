`timescale 1ns/1ps
module tb;

    reg clk = 0;
    reg reset = 1;
    reg [7:0] duty = 8'd64;
    wire pwm_out;

    pwm pwm_test(.clk(clk), .reset(reset),
                 .duty(duty), .pwm_out(pwm_out));

    always #5 clk = ~clk;   // 100 MHz clock

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        #20   reset = 0;
        #7680 duty = 8'd192;   // 3 PWM periods at 25%, then 75%
        #7680 $finish;
    end

endmodule
