`timescale 1ns / 1ps

module tb_interrupt_generator();

    // Testbench signals
    logic sys_clk = 0;
    logic sys_rst = 1;
    logic int_en  = 0;
    logic int_clr = 0;
    logic sig_in  = 0;
    logic int_out;

    int errors = 0;

    // Device Under Test
    interrupt_generator dut
        (
            .sys_clk(sys_clk),
            .sys_rst(sys_rst),
            .int_en(int_en),
            .int_clr(int_clr),
            .sig_in(sig_in),
            
            .int_out(int_out)
        );

    // 50 MHz clock (20 ns period)
    always #10 sys_clk = ~sys_clk;

    // Task to verify interrupt output
    task automatic check_output(input logic expected);
        assert (int_out === expected)
        
        else
            begin
                $error("Expected %b, received %b", expected, int_out);
                errors++;
            end
    endtask

    initial
        begin
            // TEST 1: System reset
            $display("TEST 1: System Reset");
            repeat (5) @(negedge sys_clk);
            check_output(0);    
            sys_rst = 0;
    
    
            // TEST 2: Interrupt enabled
            $display("TEST 2: Interrupt Enabled");
    
            int_en = 1;
            @(negedge sys_clk);    
            sig_in = 1;
    
            repeat (5)
                begin
                    @(negedge sys_clk);
                    check_output(1);
                end
                
            sig_in = 0;
    
    
            // TEST 3: Interrupt retention
            $display("TEST 3: Interrupt Retention");
    
            repeat (5)
                begin
                    @(negedge sys_clk);
                    check_output(1);
                end
    
    
            // TEST 4: Clear interrupt
            $display("TEST 4: Interrupt Clear");
            int_clr = 1;
    
            @(negedge sys_clk);
            check_output(0);
    
            int_clr = 0;
    
    
            // TEST 5: Interrupt disabled
            $display("TEST 5: Interrupt Disabled");
    
            int_en = 0;
            sig_in = 1;
    
            repeat (5)
                begin
                    @(negedge sys_clk);
                    check_output(0);
                end
    
            sig_in = 0;
            
            repeat (2) @(negedge sys_clk);
    
    
            // TEST 6: Single event detection
            $display("TEST 6: Single Event Detection");
    
            int_en = 1;
            sig_in = 1;
    
            @(negedge sys_clk);
            check_output(1);
            int_clr = 1;
    
            @(negedge sys_clk);
            check_output(0);
            int_clr = 0;
    
            // Input remains high without retriggering
            repeat (3)
                begin
                    @(negedge sys_clk);
                    check_output(0);
                end
    
            sig_in = 0;
                
            repeat (2) @(negedge sys_clk);
    
    
            // TEST 7: Another rising edge
            $display("TEST 7: New Rising Edge");
            sig_in = 1;
    
            @(negedge sys_clk);
            check_output(1);
    
            // Simulation results
            if (errors == 0)
                begin
                    $display("ALL TESTS PASSED");
                end
            else
                begin
                    $display("TEST FAILED: %0d errors", errors);
                end
    
            $finish;
        end
endmodule
