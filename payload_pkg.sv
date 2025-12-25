package payload_pkg;

  // 10 words * 32 bits = 320 bits in total
  typedef struct {
    logic [31:0] word[10];
  } payload_t;

  // Pack struct into 320-bit vector
  function automatic logic [319:0] pack_payload(input payload_t p);
    logic [319:0] tmp;
    for (int i = 0; i < 10; i++) begin
      tmp[i*32 +: 32] = p.word[i];
    end
    return tmp;
  endfunction

  // Unpack 320-bit vector into struct
  function automatic payload_t unpack_payload(input logic [319:0] bits);
    payload_t p;
    for (int i = 0; i < 10; i++) begin
      p.word[i] = bits[i*32 +: 32];
    end
    return p;
  endfunction

endpackage

