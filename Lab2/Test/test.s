.globl _start

.text

_start:
   # SB x0, -16(x0)
   # SH x0, -16(x0)
   # fe001823 SW x0, -16(x0)
   

   JAL   x0, -0x10
   LUI  x0, 0x12345
   AUIPC x0, 0x12345
   
   

.end

