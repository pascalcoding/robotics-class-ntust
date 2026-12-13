#!/usr/bin/env python3
"""
JetBot WASD control in a terminal - hold to move, release to stop.

Run in the JetBot terminal (JupyterLab -> Launcher -> Terminal, or SSH):
    python3 jetbot_wasd_terminal.py

Keys:  W forward | S backward | A turn left | D turn right
       SPACE / X stop immediately | + / - speed | Q quit

A terminal cannot detect "key released", so this script detects it by
timing: while you hold a key the terminal keeps sending it (key repeat).
When the repeats stop, the robot stops.
"""
import curses
import time
from jetbot import Robot

SPEED = 0.2            # forward/backward speed (0.1 - 1.0)
TURN = 0.1             # pivot-turn speed

# Timing (seconds) - tune these if the robot stutters or stops late
INITIAL_TIMEOUT = 0.55  # after first press: wait for key repeat to begin
                        # (OS has a delay before repeating, ~0.25-0.5 s)
REPEAT_TIMEOUT = 0.15   # once repeating: stop if no key within this time
                        # (increase to 0.25 if it stutters while holding)


def clamp(v):
    return max(-1.0, min(1.0, v))


def main(stdscr):
    global SPEED
    robot = Robot()
    robot.stop()
    curses.curs_set(0)
    stdscr.timeout(20)

    active = None        # currently pressed key: w/a/s/d or None
    repeating = False    # True once key-repeat has been detected
    last_event = 0.0

    def drive(k):
        if k == "w":
            robot.set_motors(clamp(SPEED), clamp(SPEED))
        elif k == "s":
            robot.set_motors(clamp(-SPEED), clamp(-SPEED))
        elif k == "a":
            robot.set_motors(clamp(-TURN), clamp(TURN))
        elif k == "d":
            robot.set_motors(clamp(TURN), clamp(-TURN))

    names = {"w": "FORWARD", "s": "BACKWARD", "a": "LEFT", "d": "RIGHT", None: "STOP"}

    try:
        while True:
            stdscr.erase()
            stdscr.addstr(0, 0, "JetBot WASD control (hold to move, release to stop)")
            stdscr.addstr(2, 0, "W fwd | S back | A left | D right | SPACE stop | +/- speed | Q quit")
            stdscr.addstr(4, 0, "State: {:<10} Speed: {:.2f}".format(names[active], SPEED))
            stdscr.refresh()

            ch = stdscr.getch()
            now = time.time()

            if ch != -1:
                k = chr(ch).lower() if 0 <= ch < 256 else ""
                if k in ("w", "a", "s", "d"):
                    if k == active:
                        repeating = True          # same key again = held down
                    else:
                        active = k                # new key = new command
                        repeating = False
                        drive(k)
                    last_event = now
                elif k in (" ", "x"):
                    active, repeating = None, False
                    robot.stop()
                elif k in ("+", "="):
                    SPEED = min(1.0, SPEED + 0.05)
                    if active:
                        drive(active)
                elif k in ("-", "_"):
                    SPEED = max(0.1, SPEED - 0.05)
                    if active:
                        drive(active)
                elif k == "q":
                    break

            # Release detection: no key events for a while -> stop
            if active is not None:
                limit = REPEAT_TIMEOUT if repeating else INITIAL_TIMEOUT
                if now - last_event > limit:
                    active, repeating = None, False
                    robot.stop()
    finally:
        robot.stop()


if __name__ == "__main__":
    curses.wrapper(main)