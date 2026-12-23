(* top *) module verilog_half_subtractor (
(* iopad_external_pin *) input wire a, 
(* iopad_external_pin *) input wire b, 
(* iopad_external_pin *) output wire diff, 
(* iopad_external_pin *) output wire diff_en, 
(* iopad_external_pin *) output wire borrow, 
(* iopad_external_pin *) output wire borrow_en 
);
assign diff_en = 1'b1;
assign borrow_en = 1'b1;
assign diff = a ^ b;
assign borrow = (~a) & b;
endmodule
