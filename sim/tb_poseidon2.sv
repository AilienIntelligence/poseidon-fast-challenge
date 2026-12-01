// Trusted simulator. Submissions do not get to replace this file.
`timescale 1ns / 1ps

module tb;
  `include "vectors.svh"
  logic clk = 0;
  logic rst_n = 0;
  logic in_valid = 0;
  logic in_ready;
  logic [63:0] in_data = 0;
  logic out_valid;
  logic out_ready = 1;
  logic [63:0] out_data;

  poseidon2_core dut (
      .clk(clk),
      .rst_n(rst_n),
      .in_valid(in_valid),
      .in_ready(in_ready),
      .in_data(in_data),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data(out_data)
  );

  always #5 clk = ~clk;

  integer v, k, seen, guard;

  task automatic send_word(input logic [63:0] word);
    begin
      @(negedge clk);
      while (!in_ready) @(negedge clk);
      in_data  = word;
      in_valid = 1;
      @(posedge clk);
    end
  endtask

  initial begin
    repeat (4) @(posedge clk);
    rst_n = 1;
    @(negedge clk);

    for (v = 0; v < NVEC; v = v + 1) begin
      for (k = 0; k < 12; k = k + 1) send_word(vec_in[v][k]);
      @(negedge clk);
      in_valid = 0;

      seen  = 0;
      guard = 0;
      while (seen < 12) begin
        @(posedge clk);
        #1;
        if (out_valid && out_ready) begin
          if (out_data !== vec_out[v][seen]) begin
            $display("mismatch vector %0d beat %0d got %h expected %h", v, seen, out_data,
                     vec_out[v][seen]);
            $fatal(1);
          end
          seen = seen + 1;
          // Hold the core for one beat so a design that drops its output fails.
          if (seen == 1) begin
            @(negedge clk);
            out_ready = 0;
            @(negedge clk);
            out_ready = 1;
          end
        end
        guard = guard + 1;
        if (guard > 20000) begin
          $display("timeout on vector %0d after %0d beats", v, seen);
          $fatal(1);
        end
      end
    end
    $display("ok %0d vectors", NVEC);
    $finish;
  end
endmodule
