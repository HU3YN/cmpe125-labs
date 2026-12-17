# Lab 6: vending machine FSM

A soda machine controller for the Basys3 board. A soda costs 25 cents and the machine takes nickels, dimes and quarters. Once it has enough money it dispenses the soda, returns any change, and is ready for the next customer.

It's a Mealy machine with five states, one for each amount it can be holding: 0, 5, 10, 15 and 20 cents. Anything that reaches 25 cents dispenses and goes back to S0. The outputs depend on the state and the coin together, so the soda and the change come out in the same clock cycle as the last coin.

| Files | What they are |
|---|---|
| `VendingMachineSim.v` | The state machine |
| `VendingMachineTB.v`, `test_vector.tv` | Testbench that replays the vector file and compares the four outputs on every clock |
| `VendingMachineBoard.v` | Board top level: debounced buttons, one coin per press, outputs held on the LEDs |

## On the board
- `sw[0]` nickel, `sw[1]` dime, `sw[2]` quarter
- Center button inserts the coin, up button resets
- `led[3]` dispense, `led[2]` return nickel, `led[1]` return dime, `led[0]` return two dimes

## Testing
55 test vectors reach every state with every coin, and cover exact payments and overpaying (for example 20 cents plus a quarter returns two dimes). The run reports 55 tests completed with 0 errors.
