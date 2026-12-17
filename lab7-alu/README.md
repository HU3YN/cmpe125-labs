# Lab 7: 32-bit ALU

An N-bit ALU in the style of the MIPS ALU, built from the 4-bit carry-lookahead adders from labs 4 and 5. N is a parameter: 32 in simulation and 4 on the board.

`F[2]` means "use -B": it inverts B and feeds the adder's carry in. `F[1:0]` picks the result.

| F | Y |
|---|---|
| 000 | A AND B |
| 001 | A OR B |
| 010 | A + B |
| 100 | A AND NOT B |
| 101 | A OR NOT B |
| 110 | A - B |
| 111 | 1 if A < B (signed), else 0 |

## Flags
- **Cout**: the adder's carry out, for add and subtract.
- **Overflow**: set when a signed add or subtract overflows, which happens when A and the adder's B input have the same sign and the sum's sign is different. `Overflow = ~(A[N-1] ^ BB[N-1]) & (A[N-1] ^ S[N-1])`, only for add and subtract.
- **Zero**: set when Y is 0.

Set less than uses the sign of A - B, corrected by the overflow bit, so it stays right even when A - B overflows (for example A = 0x80000000, B = 0x7FFFFFFF).

| Files | What they are |
|---|---|
| `ALU.v` | The ALU, the 4-bit carry-lookahead adder and its full adders |
| `ALUtb.v`, `alu_tv.tv` | Testbench that reads 37 vectors and checks Y, Cout, Overflow and Zero |
| `ALU_board.v` | 4-bit version on the Basys3: `sw[3:0]` A, `sw[7:4]` B, `sw[10:8]` F, `led[3:0]` Y, `led[4]` Cout, `led[5]` Overflow, `led[6]` Zero |

## Testing
The 37 vectors cover each operation with corner cases such as 0, -1, 0x7FFFFFFF and 0x80000000. The run reports 37 tests completed with 0 errors.
