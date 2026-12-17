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
    
    // ---------------- Mid-period change task ----
    // Changes duty from d_old to d_new when the counter reaches 'at'.
    // The current period must keep d_old; the next one must use d_new.
    task check_mid_change(input integer d_old, input integer d_new, input integer at);
        integer high_cur;
        integer high_next;
        integer i;
        begin
            // Reset so the period starts at a known point (counter = 0)
            @(negedge clk);
            reset = 1;
            duty  = d_old;
            @(negedge clk);
            reset = 0;

            high_cur = 0;
            for (i = 0; i < PERIOD; i = i + 1) begin
                if (i == at) duty = d_new;
                @(negedge clk);
                if (pwm_out) high_cur = high_cur + 1;
            end

            high_next = 0;
            repeat (PERIOD) begin
                @(negedge clk);
                if (pwm_out) high_next = high_next + 1;
            end

            tests = tests + 1;

            if (high_cur == d_old && high_next == d_new)
                $display("PASS: duty %0d->%0d at %0d  current=%0d next=%0d",
                         d_old, d_new, at, high_cur, high_next);
            else begin
                $display("FAIL: duty %0d->%0d at %0d  current=%0d (expected %0d)  next=%0d (expected %0d)",
                         d_old, d_new, at, high_cur, d_old, high_next, d_new);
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

        // Duty changes in the middle of a period
        check_mid_change(PERIOD/4, 3*PERIOD/4, PERIOD/2);
        check_mid_change(3*PERIOD/4, PERIOD/4, PERIOD/2);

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
