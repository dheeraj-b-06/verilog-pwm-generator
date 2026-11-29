`timescale 1ns / 1ps

// Variable duty-cycle PWM generator with two debounced buttons.
// 10 duty steps (10% each); 100 MHz clock -> 10 MHz PWM.
module PWM_Generator_Verilog #(
    parameter DEBOUNCE_COUNT = 25000000   // ~4 Hz sampling at 100 MHz
) (
    input  clk,
    input  increase_duty,
    input  decrease_duty,
    output PWM_OUT
);
    wire slow_clk_enable;
    reg [27:0] counter_debounce = 0;
    wire tmp1, tmp2, duty_inc;
    wire tmp3, tmp4, duty_dec;
    reg [3:0] counter_PWM = 0;
    reg [3:0] DUTY_CYCLE = 5;

    always @(posedge clk) begin
        counter_debounce <= counter_debounce + 1;
        if (counter_debounce >= DEBOUNCE_COUNT)
            counter_debounce <= 0;
    end
    assign slow_clk_enable = (counter_debounce == DEBOUNCE_COUNT);

    DFF_PWM PWM_DFF1 (clk, slow_clk_enable, increase_duty, tmp1);
    DFF_PWM PWM_DFF2 (clk, slow_clk_enable, tmp1, tmp2);
    assign duty_inc = tmp1 & ~tmp2 & slow_clk_enable;

    DFF_PWM PWM_DFF3 (clk, slow_clk_enable, decrease_duty, tmp3);
    DFF_PWM PWM_DFF4 (clk, slow_clk_enable, tmp3, tmp4);
    assign duty_dec = tmp3 & ~tmp4 & slow_clk_enable;

    always @(posedge clk) begin
        if (duty_inc == 1 && DUTY_CYCLE <= 9)
            DUTY_CYCLE <= DUTY_CYCLE + 1;
        else if (duty_dec == 1 && DUTY_CYCLE >= 1)
            DUTY_CYCLE <= DUTY_CYCLE - 1;
    end

    always @(posedge clk) begin
        counter_PWM <= counter_PWM + 1;
        if (counter_PWM >= 9)
            counter_PWM <= 0;
    end
    assign PWM_OUT = (counter_PWM < DUTY_CYCLE) ? 1'b1 : 1'b0;
endmodule

module DFF_PWM (
    input clk,
    input en,
    input D,
    output reg Q = 1'b0
);
    always @(posedge clk) begin
        if (en == 1)
            Q <= D;
    end
endmodule
