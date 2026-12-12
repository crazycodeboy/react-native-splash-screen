"""Run against a fresh CI emulator with the release APK installed."""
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


def check_launch():
    wait_for("RNSS launch")
    launch("-a", "android.intent.action.VIEW", "-d", "rnss://ready")
    left, top, right, bottom = wait_for("Taps 0")
    adb("shell", "input", "tap", str((left + right) // 2), str((top + bottom) // 2))
    wait_for("Taps 1")


launch("-S")
check_launch()
adb("shell", "input", "keyevent", "KEYCODE_HOME")
launch()
wait_for("Taps 1")
launch("--ez", "recreate", "true")
check_launch()
print("Cold launch, one hide, input, resume and Activity recreation passed")
