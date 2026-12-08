import re, subprocess, sys, time
import os
K = os.environ.get('KIOSK') or sys.exit('KIOSK=<adresse:5555> setzen (siehe tools/geraete/geraete.env)')
def dump():
    return subprocess.run(['adb', '-s', K, 'shell', 'sh', '/data/local/tmp/ui.sh'], capture_output=True, text=True).stdout
def find(text, s=None):
    s = s or dump()
    for m in re.finditer(r'(?:text|content-desc)="([^"]+)"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', s):
        t = m.group(1).replace('&#10;', ' | ')
        x1, y1, x2, y2 = map(int, m.group(2, 3, 4, 5))
        if text in t and x2 > x1 and y2 > y1:
            return (x1 + x2) // 2, (y1 + y2) // 2, t
    return None
def tap(text, wait=2.0, tries=3):
    for _ in range(tries):
        f = find(text)
        if f:
            subprocess.run(['adb', '-s', K, 'shell', 'input', 'tap', str(f[0]), str(f[1])])
            print('tap', text, '->', f[2][:60]); time.sleep(wait); return True
        time.sleep(1.5)
    print('NICHT GEFUNDEN', text); return False
if __name__ == '__main__':
    for t in sys.argv[1:]:
        if t.startswith('swipe:'):
            subprocess.run(['adb', '-s', K, 'shell', 'input', 'swipe', *t[6:].split(',')]); time.sleep(1); continue
        if not tap(t): sys.exit(1)
