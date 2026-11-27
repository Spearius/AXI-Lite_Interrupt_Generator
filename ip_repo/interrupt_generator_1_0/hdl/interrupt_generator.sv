`timescale 1ns / 1ps

module interrupt_generator
    (
        input  logic sys_clk,
        input  logic sys_rst,
        input  logic int_en,
        input  logic int_clr,
        input  logic sig_in,
        
        output logic int_out
    );
    
    logic sig_in_d;
    logic rising_edge;

    // Detect the rising edge of the input signal
    assign rising_edge = sig_in & ~sig_in_d;

    always_ff @(posedge sys_clk)
        begin
            if (sys_rst)
                begin
                    sig_in_d <= 1'b0;
                    int_out  <= 1'b0;
                end
                
            else
                begin
                    // Store the previous input value
                    sig_in_d <= sig_in;
                    
                    // Clear the interrupt
                    if (int_clr)
                        begin
                            int_out <= 1'b0;
                        end
                            
                    // Generate an interrupt
                    else if (int_en && rising_edge)
                        begin
                            int_out <= 1'b1;
                        end
                end
        end

endmodule
