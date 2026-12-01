// Reference Poseidon2 permutation. One Goldilocks multiply per cycle.
// Correct, and slow on purpose: a submission replaces this file.
//
// Beats are canonical field elements, limb 0 first. `in_ready` may fall during
// a permutation. `out_valid` stays high until `out_ready` takes the beat.
`include "poseidon2_const.svh"

module poseidon2_core (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        in_valid,
    output logic        in_ready,
    input  logic [63:0] in_data,
    output logic        out_valid,
    input  logic        out_ready,
    output logic [63:0] out_data
);
  localparam logic [3:0] P_IDLE = 0;
  localparam logic [3:0] P_LOAD = 1;
  localparam logic [3:0] P_PRE = 2;
  localparam logic [3:0] P_EXT_ADD = 3;
  localparam logic [3:0] P_EXT_SBOX = 4;
  localparam logic [3:0] P_EXT_LIN = 5;
  localparam logic [3:0] P_INT_ADD = 6;
  localparam logic [3:0] P_INT_SBOX = 7;
  localparam logic [3:0] P_INT_SUM = 8;
  localparam logic [3:0] P_INT_MIX = 9;
  localparam logic [3:0] P_EMIT = 10;

  logic [767:0] st;
  logic [63:0] x2, x3, x4, prod, sum;
  logic [3:0] phase;
  logic [4:0] round_i;
  logic [3:0] idx, step;
  logic half;

  assign in_ready = phase == P_IDLE || phase == P_LOAD;

  function automatic logic [63:0] gadd(input logic [63:0] a, b);
    logic [64:0] sum_ab;
    begin
      sum_ab = {1'b0, a} + {1'b0, b};
      if (sum_ab >= 65'h0FFFFFFFF00000001) sum_ab = sum_ab - 65'h0FFFFFFFF00000001;
      gadd = sum_ab[63:0];
    end
  endfunction

  function automatic logic [63:0] greduce(input logic [127:0] x_in);
    logic [127:0] x;
    integer fold;
    begin
      x = x_in;
      for (fold = 0; fold < 6; fold = fold + 1) begin
        if (x[127:64] != 0)
          x = {64'b0, x[63:0]} + ({64'b0, x[127:64]} * 128'h00000000FFFFFFFF);
      end
      if (x >= 128'hFFFFFFFF00000001) x = x - 128'hFFFFFFFF00000001;
      greduce = x[63:0];
    end
  endfunction

  function automatic logic [63:0] gmul(input logic [63:0] a, b);
    gmul = greduce({64'b0, a} * {64'b0, b});
  endfunction

  function automatic logic [63:0] elem(input logic [767:0] s, input integer i);
    elem = s[64*i+:64];
  endfunction

  function automatic logic [767:0] set_elem(
      input logic [767:0] s, input integer i, input logic [63:0] v);
    begin
      set_elem = s;
      set_elem[64*i+:64] = v;
    end
  endfunction

  function automatic logic [255:0] mat4(input logic [255:0] x);
    logic [63:0] x0, x1, x2, x3, t01, t23, t0123, t01123, t01233;
    begin
      x0 = x[63:0];
      x1 = x[127:64];
      x2 = x[191:128];
      x3 = x[255:192];
      t01 = gadd(x0, x1);
      t23 = gadd(x2, x3);
      t0123 = gadd(t01, t23);
      t01123 = gadd(t0123, x1);
      t01233 = gadd(t0123, x3);
      x3 = gadd(t01233, gadd(x0, x0));
      x1 = gadd(t01123, gadd(x2, x2));
      x0 = gadd(t01123, t01);
      x2 = gadd(t01233, t23);
      mat4 = {x3, x2, x1, x0};
    end
  endfunction

  function automatic logic [767:0] external_linear(input logic [767:0] s);
    logic [767:0] t;
    logic [63:0] sums[0:3];
    integer i, k;
    begin
      t[255:0] = mat4(s[255:0]);
      t[511:256] = mat4(s[511:256]);
      t[767:512] = mat4(s[767:512]);
      for (k = 0; k < 4; k = k + 1)
        sums[k] = gadd(gadd(elem(t, k), elem(t, k + 4)), elem(t, k + 8));
      for (i = 0; i < 12; i = i + 1)
        t = set_elem(t, i, gadd(elem(t, i), sums[i%4]));
      external_linear = t;
    end
  endfunction

  function automatic logic [63:0] sum12(input logic [767:0] s);
    integer i;
    begin
      sum12 = 0;
      for (i = 0; i < 12; i = i + 1) sum12 = gadd(sum12, elem(s, i));
    end
  endfunction

  integer limb;
  logic [767:0] nxt;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      phase <= P_IDLE;
      out_valid <= 0;
      out_data <= 0;
      idx <= 0;
      step <= 0;
      round_i <= 0;
      half <= 0;
    end else begin
      case (phase)
        P_IDLE: begin
          out_valid <= 0;
          if (in_valid) begin
            st <= set_elem(st, 0, in_data);
            idx <= 1;
            phase <= P_LOAD;
          end
        end
        P_LOAD: begin
          if (in_valid) begin
            st <= set_elem(st, idx, in_data);
            if (idx == 11) phase <= P_PRE;
            else idx <= idx + 1;
          end
        end
        P_PRE: begin
          st <= external_linear(st);
          round_i <= 0;
          half <= 0;
          phase <= P_EXT_ADD;
        end
        P_EXT_ADD: begin
          nxt = st;
          for (limb = 0; limb < 12; limb = limb + 1) begin
            nxt = set_elem(
                nxt, limb,
                gadd(elem(st, limb), half ? terminal_rc(round_i, limb) : initial_rc(round_i, limb))
            );
          end
          st <= nxt;
          idx <= 0;
          step <= 0;
          phase <= P_EXT_SBOX;
        end
        P_EXT_SBOX, P_INT_SBOX: begin
          case (step)
            0: begin
              x2   <= gmul(elem(st, idx), elem(st, idx));
              step <= 1;
            end
            1: begin
              x4   <= gmul(x2, x2);
              step <= 2;
            end
            2: begin
              x3   <= gmul(x2, elem(st, idx));
              step <= 3;
            end
            default: begin
              st   <= set_elem(st, idx, gmul(x3, x4));
              step <= 0;
              if (phase == P_INT_SBOX) phase <= P_INT_SUM;
              else if (idx == 11) begin
                idx   <= 0;
                phase <= P_EXT_LIN;
              end else idx <= idx + 1;
            end
          endcase
        end
        P_EXT_LIN: begin
          st <= external_linear(st);
          if (round_i == 3) begin
            round_i <= 0;
            if (half == 0) phase <= P_INT_ADD;
            else begin
              idx   <= 0;
              phase <= P_EMIT;
            end
          end else begin
            round_i <= round_i + 1;
            phase   <= P_EXT_ADD;
          end
        end
        P_INT_ADD: begin
          st    <= set_elem(st, 0, gadd(elem(st, 0), internal_rc(round_i)));
          idx   <= 0;
          step  <= 0;
          phase <= P_INT_SBOX;
        end
        P_INT_SUM: begin
          sum   <= sum12(st);
          idx   <= 0;
          step  <= 0;
          phase <= P_INT_MIX;
        end
        P_INT_MIX: begin
          if (step == 0) begin
            prod <= gmul(elem(st, idx), matrix_diag(idx));
            step <= 1;
          end else begin
            st   <= set_elem(st, idx, gadd(sum, prod));
            step <= 0;
            if (idx == 11) begin
              idx <= 0;
              if (round_i == 21) begin
                half    <= 1;
                round_i <= 0;
                phase   <= P_EXT_ADD;
              end else begin
                round_i <= round_i + 1;
                phase   <= P_INT_ADD;
              end
            end else idx <= idx + 1;
          end
        end
        P_EMIT: begin
          out_valid <= 1;
          out_data  <= elem(st, idx);
          if (out_ready) begin
            if (idx == 11) phase <= P_IDLE;
            else idx <= idx + 1;
          end
        end
        default: phase <= P_IDLE;
      endcase
    end
  end
endmodule
