"""Run the generated example (--example) or the duplicate-show test app."""
import argparse
import re
import subprocess
import time
import xml.etree.ElementTree as ET

ACTIVITY = "com.helloworld/.MainActivity"


def adb(*args):
    return subprocess.check_output(["adb", "-e", *args], text=True, timeout=25)


def wait_for(label):
    end = time.monotonic() + 45
    while time.monotonic() < end:
        result = adb("shell", "uiautomator", "dump", "/sdcard/rnss.xml")
        if "dumped" not in result:
            continue
        root = ET.fromstring(adb("exec-out", "cat", "/sdcard/rnss.xml"))
        for node in root.iter("node"):
            if label in (node.get("text"), node.get("content-desc")):
                print("Visible:", label, flush=True)
                return [int(n) for n in re.findall(r"\d+", node.get("bounds"))]
    raise RuntimeError("Timed out waiting for " + label)


def launch(*args):
    adb("shell", "am", "start", "-W", "-n", ACTIVITY, *args)


def tap_counter(count):
    left, top, right, bottom = wait_for(f"Taps {count}")
    adb("shell", "input", "tap", str((left + right) // 2), str((top + bottom) // 2))
    wait_for(f"Taps {count + 1}")


def check_launch():
    wait_for("RNSS launch")
    launch("-a", "android.intent.action.VIEW", "-d", "rnss://ready")
    tap_counter(0)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--example", action="store_true")
    args = parser.parse_args()
    launch("-S")
    if args.example:
        # The example hides the splash itself. A fast launch can skip a visible Hello.
        wait_for("Welcome home")
        tap_counter(0)
    else:
        check_launch()
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    launch()
    if args.example:
        tap_counter(1)
        print("Generated example passed on cold launch and resume")
    else:
        wait_for("Taps 1")
        launch("--ez", "recreate", "true")
        check_launch()
        print("Cold launch, one hide, input, resume and Activity recreation passed")


if __name__ == "__main__":
    main()
