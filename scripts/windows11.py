"""Pone un prefix de Wine en Windows 11 (build 22000) editando user.reg y system.reg.

Wine debe estar cerrado. Se guarda una copia .bak de cada archivo.
"""
import re
import shutil
import sys

prefix = sys.argv[1].rstrip("/")
user_reg = f"{prefix}/user.reg"
system_reg = f"{prefix}/system.reg"

for path in (user_reg, system_reg):
    shutil.copy2(path, path + ".bak")

with open(user_reg, encoding="utf-8", errors="surrogateescape") as f:
    u = f.read()
if '[Software\\\\Wine] ' not in u:
    u += '\n[Software\\\\Wine] 1797120000\n#time=1dd8a7dea0f7e78\n"Version"="win11"\n'
elif '"Version"="win11"' not in u:
    u = re.sub(r'(\[Software\\\\Wine\] [^\n]*\n(#time=[^\n]*\n)?)', r'\1"Version"="win11"\n', u, count=1)
with open(user_reg, "w", encoding="utf-8", errors="surrogateescape") as f:
    f.write(u)

with open(system_reg, encoding="utf-8", errors="surrogateescape") as f:
    s = f.read()
m = re.search(r'\[Software\\\\Microsoft\\\\Windows NT\\\\CurrentVersion\] [^\n]*\n(.*?)\n\n', s, re.S)
if m:
    block = re.sub(r'"CurrentBuild(Number)?"="\d+"', lambda x: f'"CurrentBuild{x.group(1) or ""}"="22000"', m.group(1))
    s = s[:m.start(1)] + block + s[m.end(1):]
with open(system_reg, "w", encoding="utf-8", errors="surrogateescape") as f:
    f.write(s)
print("Windows 11 (22000) configurado")
