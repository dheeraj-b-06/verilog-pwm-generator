`timescale 1ns / 1ps

module tb_PWM_Generator_Verilog;
    reg clk;
    reg increase_duty;
    reg decrease_duty;
    wire PWM_OUT;
    integer errors = 0;

    // DEBOUNCE_COUNT = 1 so button presses register quickly in simulation
    PWM_Generator_Verilog #(.DEBOUNCE_COUNT(1)) uut (
        .clk(clk),
        .increase_duty(increase_duty),
        .decrease_duty(decrease_duty),
        .PWM_OUT(PWM_OUT)
    );

    initial begin
        $dumpfile("pwm.vcd");
        $dumpvars(0, tb_PWM_Generator_Verilog);
    end

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task press_inc;
        begin
            increase_duty = 1; #100;
            increase_duty = 0; #100;
        end
    endtask

    task press_dec;
        begin
            decrease_duty = 1; #100;
            decrease_duty = 0; #100;
        end
    endtask

    task check;
        input [3:0] expected;
        begin
            if (uut.DUTY_CYCLE !== expected) begin
                $display("FAIL: t=%0t DUTY_CYCLE=%0d, expected %0d", $time, uut.DUTY_CYCLE, expected);
                errors = errors + 1;
            end else
                $display("PASS: t=%0t DUTY_CYCLE=%0d", $time, uut.DUTY_CYCLE);
        end
    endtask

    initial begin
        increase_duty = 0;
        decrease_duty = 0;
        #100;
        check(5);
        press_inc; check(6);
        press_inc; check(7);
        press_inc; check(8);
        press_dec; check(7);
        press_dec; check(6);
        press_dec; check(5);
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("FAIL: %0d error(s)", errors);
        $finish;
    end
endmodule
