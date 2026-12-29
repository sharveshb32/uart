# UART Transmitter and Receiver in Verilog

A UART transmitter and receiver with a self-checking loopback testbench. The frame has 1 start bit, 8 data bits (LSB first), no parity and 1 stop bit.

The default setting is 115200 baud with a 100 MHz clock.

## Files

| File | Contents |
|---|---|
| `uart_tx.v` | Transmitter with a four-state FSM |
| `uart_rx.v` | Receiver with an input synchronizer and frame error flag |
| `tb.v` | Sends all 256 byte values from the transmitter to the receiver |

## Ports

### uart_tx

| Port | Direction | Function |
|---|---|---|
| `clk` | input | System clock |
| `rst` | input | Synchronous reset, active high |
| `start` | input | Pulse to send `data` |
| `data[7:0]` | input | Byte to send |
| `tx` | output | Serial output, 1 when idle |
| `busy` | output | 1 during a transmission |

### uart_rx

| Port | Direction | Function |
|---|---|---|
| `clk` | input | System clock |
| `rst` | input | Synchronous reset, active high |
| `rx` | input | Serial input |
| `data[7:0]` | output | Received byte |
| `valid` | output | One-clock pulse when the byte is good |
| `frame_err` | output | One-clock pulse when the stop bit is 0 |

## Parameter

`CLKS_PER_BIT` = clock frequency / baud rate. The default is 868.

## How it works

The receiver passes `rx` through two flip-flops to decrease the risk of metastability. After it finds the start edge, it waits half a bit and checks the line again. It then samples once each bit time, near the center of the bit.

## Run the testbench

```
iverilog -o sim uart_tx.v uart_rx.v tb.v
vvp sim
```

## Timing test

I changed `CLKS_PER_BIT` on the transmitter only, to make the two sides run at different speeds.

| Transmitter | Receiver | Difference | Bytes tested | Result |
|---|---|---|---|---|
| 868 | 868 | 0% | all 256 | no errors |
| 885 | 868 | about 2% | `A5` only | received correctly |
| 920 | 868 | about 6% | all 256 | 128 frame errors |

At 6%, the receiver samples the stop bit while D7 is still on the line. Bytes with D7 = 0 (`00` to `7F`) give a frame error. Bytes with D7 = 1 pass, but only because D7 looks like a stop bit.

## Limits

- No parity bit
- No FIFO
- Tested in simulation only


https://www.edaplayground.com/x/uGqX
