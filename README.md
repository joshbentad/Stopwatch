# Lab 6 – Stopwatch

## Introduction

The purpose of this lab is to design and implement a digital stopwatch on an FPGA board using Verilog. The stopwatch utilizes timers, counters, pushbuttons, and a seven-segment display driver to measure and display elapsed time in minutes, seconds, and hundredths of a second.

The stopwatch allows the user to start, pause, continue, and reset the displayed time using the pushbuttons available on the FPGA board.

## Objectives

- Design and implement a digital stopwatch using Verilog.
- Utilize the 100 MHz system clock to generate accurate timing intervals.
- Implement counters for minutes, seconds, and hundredths of a second.
- Implement start, pause, continue, and reset functionality.
- Display elapsed time using the seven-segment display driver.
- Verify the functionality of the design through simulation and FPGA implementation.

---

## Stopwatch Design and Implementation

### Display Format

The stopwatch displays elapsed time using six seven-segment digits in the following format:

**MM.SS.FF**

| Digits | Description | Range |
|---|---|---|
| MM | Minutes | 00–59 |
| SS | Seconds | 00–59 |
| FF | Hundredths of a second | 00–99 |

The decimal points are used as separators between the minutes, seconds, and hundredths of a second.

For example, a displayed value of `02.35.48` represents 2 minutes, 35 seconds, and 48 hundredths of a second.

### Timer

The FPGA board utilizes a 100 MHz system clock. Since the stopwatch must update every hundredth of a second, a timer is used to generate an enable pulse every 10 milliseconds.

The required number of clock cycles is calculated as follows:

Clock frequency = 100,000,000 Hz

Timing interval = 0.01 seconds

Clock cycles = 100,000,000 × 0.01

Clock cycles = 1,000,000

Therefore, the timer must generate an enable pulse every 1,000,000 clock cycles. For a timer that starts counting at zero, the final counter value is 999,999.

### Counter Implementation

The stopwatch utilizes three counting stages to keep track of elapsed time.

| Counter | Maximum Value | Rollover Operation |
|---|---:|---|
| Hundredths of a second | 99 | Resets to 00 and increments seconds |
| Seconds | 59 | Resets to 00 and increments minutes |
| Minutes | 59 | Resets to 00 |

The hundredths-of-a-second counter increments whenever the timer generates an enable pulse while the stopwatch is running.

When the hundredths counter reaches 99, the next increment resets it to zero and increments the seconds counter. Similarly, when the seconds counter reaches 59, the next second resets it to zero and increments the minutes counter.

After reaching 59.59.99, the stopwatch can roll over to 00.00.00.

### Start, Pause, and Continue Functionality

The middle pushbutton controls whether the stopwatch is running or paused.

When the middle pushbutton is pressed, the running state of the stopwatch toggles.

- The first button press starts the stopwatch.
- The second button press pauses the stopwatch.
- The third button press continues the stopwatch from its previously stored value.

While the stopwatch is paused, the counters retain their current values.

The `button.v` module can be used to synchronize and debounce the pushbutton input while generating a single clock-cycle pulse for each button press.

### Reset Functionality

The CPU reset pushbutton is used to reset the stopwatch. When reset is asserted, the minutes, seconds, and hundredths-of-a-second counters are cleared.

The seven-segment display returns to `00.00.00`.

### Seven-Segment Display Driver

The seven-segment display driver developed in Lab 5 can be reused to display the elapsed time.

The driver utilizes time-multiplexing to rapidly switch between the individual display digits, allowing all six digits to appear illuminated simultaneously.

Each digit receives its corresponding numerical value, digit enable signal, and decimal point configuration.

---

## FPGA Implementation

### FPGA Connections

| FPGA Component | Function |
|---|---|
| 100 MHz clock | System clock |
| Middle pushbutton | Start, pause, and continue |
| CPU reset pushbutton | Reset stopwatch |
| Seven-segment display | Displays elapsed time |
| Decimal points | Separate minutes, seconds, and hundredths |

### Example Operation

| Action | Expected Display |
|---|---|
| Reset stopwatch | 00.00.00 |
| Press middle button | Stopwatch begins counting |
| One second elapses | 00.01.00 |
| Ten seconds elapse | 00.10.00 |
| Press middle button | Stopwatch pauses |
| Press middle button again | Stopwatch resumes counting |
| One minute of elapsed time | 01.00.00 |
| Press CPU reset button | 00.00.00 |

---

## Testbench and Simulation

The testbench is used to verify the functionality of the stopwatch before implementing the design on the FPGA board.

The expected functionality includes:

- Correct generation of timing enable pulses.
- Correct incrementing of the hundredths-of-a-second counter.
- Correct rollover from hundredths of a second to seconds.
- Correct rollover from seconds to minutes.
- Correct start, pause, and continue functionality.
- Retention of elapsed time while paused.
- Correct reset functionality.
- Correct seven-segment display output.

### Stopwatch Simulation

<img width="476" height="233" alt="image" src="https://github.com/user-attachments/assets/9fe76273-6da5-4895-b37e-3e95433e3142" />


---

## Conclusion

This lab demonstrates the design and implementation of a digital stopwatch using Verilog and an FPGA board. The stopwatch combines timers, counters, pushbutton conditioning, and a seven-segment display driver to measure and display elapsed time.

The lab also demonstrates how multiple counters can work together to represent different units of time and how enable signals can be used to control sequential circuits.

Through this project, the concepts of synchronous digital design, counter rollover, timing control, and time-multiplexed displays are further reinforced. The stopwatch provides a practical application of the modules and techniques introduced in previous labs.
