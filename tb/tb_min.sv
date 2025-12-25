`timescale 1ns/1ps

module tb_min;
  // --- DPI-C ---
  // Собрать полезную нагрузку (структуру 10x32 = 320 бит) на стороне C.
  import "DPI-C" function void c_build_payload(output logic [319:0] payload);
  // Принять/распечатать полученный из DUT результат на стороне C.
  import "DPI-C" function void c_capture_payload(input logic [319:0] payload);

  // Тип структуры с полезной нагрузкой
  import payload_pkg::*;

  logic       clk;
  logic       reset;

  // Структурное представление данных
  payload_t   d_in_s;
  payload_t   d_out_s;

  // Битовое представление для DUT и DPI-C
  logic [319:0] d_in_bits;
  logic [319:0] d_out_bits;

  // DUT
  PIPO dut (
    .clk   (clk),
    .reset (reset),
    .d_in  (d_in_bits),
    .d_out (d_out_bits)
  );

  // clock
  initial clk = 1'b0;
  always  #5ns clk = ~clk;

  initial begin
    // init
    reset  = 1'b0;
    d_in_s = '0;

    // sync reset for 1 clock
    @(posedge clk);
    reset  <= 1'b1;
    d_in_s <= '0;
    @(posedge clk);
    reset <= 1'b0;

    // получить 320-bit payload из C
    c_build_payload(d_in_bits);

    // обновить структурное представление входа из битового вектора
    d_in_s = unpack_payload(d_in_bits);

    // drive input, wait capture
    @(posedge clk); // capture into d_out_bits
    @(posedge clk); // settle / observe

    // отдать d_out_bits в C (C печатает как 10 слов по 32 бита)
    c_capture_payload(d_out_bits);

    // обновить структурное представление выхода
    d_out_s = unpack_payload(d_out_bits);

    // на всякий случай покажем 1-е слово уже из структуры
    $display("[SV] dut.d_out_s.word0=0x%08x", d_out_s.word[0]);
    #1ns;
    $finish;
  end
endmodule


