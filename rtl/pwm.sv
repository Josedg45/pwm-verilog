`timescale 1ns/1ps

// PWM generator: free-running counter + comparator.
// pwm_out is high while counter < duty_reg.
// duty is latched into duty_reg at the end of each period, so changing it
// mid-period never produces an extra pulse.
module pwm #(parameter WIDTH = 8) (
            input   clk,
            input   reset,
            input   [WIDTH-1:0] duty,
            output  reg pwm_out);

    reg [WIDTH-1:0] counter;
    reg [WIDTH-1:0] duty_reg;

    always @(posedge clk) begin
        if (reset) begin
            counter  <= 0;
            duty_reg <= duty;
            pwm_out  <= 0;
        end else begin
            counter <= counter + 1;
            if (counter == {WIDTH{1'b1}})   // last count of the period
                duty_reg <= duty;
            pwm_out <= (counter < duty_reg);
        end
    end

endmodule
