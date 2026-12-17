# Lab 8: single-port and dual-port RAM

Three 128 x 8-bit memories, each with its own testbench.

The single-port RAM writes on the rising clock edge and reads without a clock, so writes are synchronous and reads are asynchronous.

| Design | What it does | Testbench checks |
|---|---|---|
| `ram_single` | One address, one write enable, one clock | Writes a pattern to 4 addresses and reads it back |
| `ram_dual` | Two ports on one shared memory, each with its own clock (100 MHz and about 71 MHz in the testbench) | Port 1 writes and port 2 reads it back, then port 2 writes inverted data and port 1 reads it back |
| `ram_true_dual` | Two ports that can both read and write on one shared clock. If both write the same address in the same cycle, port 1 wins | Both ports write different addresses at once, both write the same address (port 1 wins), and port 1 writes while port 2 reads |

All seven checks print PASS.
