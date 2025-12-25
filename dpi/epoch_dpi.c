#include <stdint.h>
#include <stdio.h>
#include <time.h>
#include "svdpi.h"

// Return Linux epoch seconds (UTC) as 64-bit unsigned.
uint64_t c_get_epoch(void) {
  // time() is enough here; if you want higher resolution later, switch to clock_gettime.
  time_t t = time(NULL);
  if (t < 0) {
    return 0;
  }
  return (uint64_t)t;
}

static uint32_t g_last_q4 = 0;

// Called from SystemVerilog: captures 4-bit output (packed into int unsigned).
void c_capture_q(uint32_t q4) {
  g_last_q4 = (q4 & 0xFu);
  printf("[C] captured PIPO d_out[3:0] = 0x%X\n", g_last_q4);
  fflush(stdout);
}

// Optional helper if you later want to query the last seen value from SV.
uint32_t c_get_last_q4(void) {
  return g_last_q4;
}

// ---- 320-bit payload helpers (10 x 32-bit words) ----
// Теперь используем packed-вектор [319:0] на стороне SV.
// В C это приходит как массив 32-битных чанков svBitVecVal[10].

// SV: import "DPI-C" function void c_build_payload(output logic [319:0] payload);
void c_build_payload(svBitVecVal* payload) {
  if (!payload) return;

  uint64_t epoch = c_get_epoch();

  // payload[0] = bits [31:0], payload[1] = [63:32], ... (LSB-first)
  payload[0] = (svBitVecVal)(epoch & 0xFFFFFFFFu);
  payload[1] = (svBitVecVal)((epoch >> 32) & 0xFFFFFFFFu);
  for (int i = 2; i < 10; i++) {
    payload[i] = (svBitVecVal)(0xA5A50000u | (uint32_t)i);
  }
}

// SV: import "DPI-C" function void c_capture_payload(input logic [319:0] payload);
void c_capture_payload(const svBitVecVal* payload) {
  if (!payload) return;

  printf("[C] captured PIPO payload (10x32):\n");
  for (int i = 0; i < 10; i++) {
    printf("[C]   word[%d] = 0x%08X\n", i, (uint32_t)payload[i]);
  }
  fflush(stdout);
}


