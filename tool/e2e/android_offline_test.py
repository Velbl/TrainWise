"""Proves on an Android device or emulator that saved records survive a force
stop, airplane mode, an update and a reboot.

  flutter build apk --release --target-platform android-arm64,android-x64
  python tool/e2e/android_offline_test.py emulator-5554

A second argument is the APK of an earlier version to update from, to prove
that a database migration keeps the records.

Emulators only: it uninstalls TrainWise first, which deletes its data.
"""
import re
import subprocess
import sys
import time
from pathlib import Path

SERIAL = sys.argv[1] if len(sys.argv) > 1 else ''
if not SERIAL.startswith('emulator-'):
    sys.exit('Pass an emulator serial; a real phone would lose its data.')
PACKAGE = 'io.github.velbl.trainwise'
APK = Path(__file__).parents[2] / 'build/app/outputs/flutter-apk/app-release.apk'
OLD = sys.argv[2] if len(sys.argv) > 2 else str(APK)
failed = False


def adb(*args, check=True):
    return subprocess.run(
        ['adb', '-s', SERIAL, *args], check=check, capture_output=True,
        text=True, encoding='utf-8', errors='replace').stdout


def shell(*args, check=True):
    return adb('shell', *args, check=check)


def screen():
    """[(label, x, y)] of everything on the screen."""
    shell('uiautomator', 'dump', '/sdcard/ui.xml', check=False)
    xml = shell('cat', '/sdcard/ui.xml', check=False)
    nodes = []
    for node in re.findall(r'<node [^>]*>', xml):
        label = re.search(r'content-desc="([^"]*)"', node)[1] or \
            re.search(r' text="([^"]*)"', node)[1]
        x1, y1, x2, y2 = map(int, re.findall(r'\d+', re.search(
            r'bounds="([^"]*)"', node)[1]))
        if label:
            nodes.append((label, (x1 + x2) // 2, (y1 + y2) // 2))
    return nodes


def wait(pattern, seconds=60):
    end = time.time() + seconds
    while time.time() < end:
        for label, x, y in screen():
            if match := re.search(pattern, label):
                return match, x, y
        time.sleep(0.5)
    raise SystemExit(f'Not on the screen: {pattern}\n{screen()}')


def tap(pattern):
    _, x, y = wait(pattern)
    shell('input', 'tap', str(x), str(y))


def open_check():
    """Cold start up to the Device check page; returns the record count."""
    # Right after booting or installing, Android may not launch anything yet,
    # or keep a window of its own in front. Only the first start has a time.
    end = time.time() + 90
    ms = None
    while True:
        out = shell('am', 'start', '-W', '-n', f'{PACKAGE}/.MainActivity',
                    check=False)
        ms = ms or re.search(r'LaunchState: COLD.*?TotalTime: (\d+)', out,
                             re.DOTALL)
        focus = shell('dumpsys', 'window', 'displays').split(
            'mCurrentFocus')[-1].split('\n')[0]
        crash = adb('logcat', '-d', '-b', 'crash')
        if PACKAGE in crash or 'Application Error' in focus:
            raise SystemExit(f'TrainWise crashed.\n{crash[-3000:]}')
        if 'Not Responding' in focus:
            if PACKAGE in focus:
                raise SystemExit('TrainWise is not responding.')
            # A slow emulator's own dialog, mostly System UI after a reboot.
            for label, x, y in screen():
                if label == 'Wait':
                    shell('input', 'tap', str(x), str(y))
        if ms and f'{PACKAGE}/' in focus:
            break
        print('      not in front yet:', focus.strip(' ='), '|',
              ' '.join(out.split())[60:200], flush=True)
        if time.time() > end:
            raise SystemExit(f'TrainWise is not in front.\n{screen()}\n' + adb(
                'logcat', '-d', '-t', '60', '*:E'))
        time.sleep(2)
    print('      cold start', ms[1], 'ms', flush=True)
    tap(r'^(Settings|Podešavanja)')
    tap(r'^Device check')
    return int(wait(r'Saved test records: (\d+)')[0][1])


def save(expected):
    tap(r'^Save a test record$')
    wait(rf'Saved test records: {expected}\b')
    for label, _, _ in screen():
        if match := re.search(r'Saving took \d+ ms', label):
            print('     ', match[0])


def check(ok, what):
    global failed
    failed |= not ok
    print('ok   ' if ok else 'FAILED', what, flush=True)


def booted():
    adb('wait-for-device')
    while shell('getprop', 'sys.boot_completed', check=False).strip() != '1':
        time.sleep(1)
    time.sleep(5)


booted()
adb('uninstall', PACKAGE, check=False)
adb('install', OLD)
check(open_check() == 0, 'fresh install starts empty')
for i in range(1, 4):
    save(i)
    shell('am', 'force-stop', PACKAGE)
    check(open_check() == i, f'record {i} survived a force stop')

shell('cmd', 'connectivity', 'airplane-mode', 'enable')
shell('am', 'force-stop', PACKAGE)
check(open_check() == 3, 'opens in airplane mode with all records')
save(4)
shell('am', 'force-stop', PACKAGE)
check(open_check() == 4, 'a record saved offline survived')

adb('install', '-r', str(APK))
check(open_check() == 4, 'records survived an update')

save(5)
adb('reboot')
time.sleep(5)
booted()
on = shell('cmd', 'connectivity', 'airplane-mode').strip()
check(open_check() == 5, f'records survived a reboot (airplane mode {on})')
shell('cmd', 'connectivity', 'airplane-mode', 'disable')
sys.exit(1 if failed else 0)
