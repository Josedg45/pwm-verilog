`timescale 1ns/1ps

module tb;

    // ---------------- Parameters ----------------
    localparam WIDTH  = 8;
    localparam PERIOD = 2**WIDTH;

    // ---------------- Signals -------------------
    reg             clk = 0;
    reg             reset = 1;
    reg [WIDTH-1:0] duty = 8'd64;
    wire            pwm_out;

    integer errors = 0;
    integer tests  = 0;


    // ---------------- DUT -----------------------
    pwm #(.WIDTH(WIDTH)) dut (
        .clk    (clk),
        .reset  (reset),
        .duty   (duty),
        .pwm_out(pwm_out)
    );

    always #5 clk = ~clk;   // 100 MHz clock


    // ---------------- Check task ----------------
    
    task check_duty(input integer d);
        integer high;
        integer expected;
        begin
            @(negedge clk);
            duty = d;

            repeat (PERIOD) @(posedge clk);

            high = 0;
            repeat (PERIOD) begin
                @(posedge clk);
                if (pwm_out) high = high + 1;
            end

            expected = d;
            tests = tests + 1;

            if (high == expected)
                $display("PASS: duty=%0d  high=%0d/%0d", d, high, PERIOD);
            else begin
                $display("FAIL: duty=%0d  expected=%0d  got=%0d", d, expected, high);
                errors = errors + 1;
            end

        end
    endtask
    
    // ---------------- Test sequence -------------
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        repeat (3) @(posedge clk);
        @(negedge clk) reset = 0;


        // Edge cases and typical values
        check_duty(0);
        check_duty(1);
        check_duty(64);
        check_duty(128);
        check_duty(192);
        check_duty(PERIOD - 1);

        $display("--------------------------------");
        if (errors == 0)
            $display("ALL %0d TESTS PASSED", tests);
        else
            $display("%0d OF %0d TESTS FAILED", errors, tests);
        $display("--------------------------------");

        // Non-zero exit code on failure, so make and CI detect it
        if (errors != 0) $fatal(1);
        $finish;
    end

endmodule
