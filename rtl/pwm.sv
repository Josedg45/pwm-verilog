`timescale 1ns/1ps

// PWM generator: free-running counter + comparator.
// pwm_out is high while counter < duty.
module pwm #(parameter WIDTH = 8) (
            input   clk,
            input   reset,
            input   [WIDTH-1:0] duty,
            output  reg pwm_out);

    reg [WIDTH-1:0] counter;

    always @(posedge clk) begin
        if (reset) begin
            counter <= 0;
            pwm_out <= 0;
        end else begin
            counter <= counter + 1;
            pwm_out <= (counter < duty);
        end
    end

endmodule
