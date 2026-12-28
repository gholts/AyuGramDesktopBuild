import os
import signal
import subprocess
import sys

process = subprocess.Popen(sys.argv[2:], start_new_session=True)
try:
    status = process.wait(int(sys.argv[1]))
except subprocess.TimeoutExpired:
    os.killpg(process.pid, signal.SIGINT)
    try:
        process.wait(300)
    except subprocess.TimeoutExpired:
        os.killpg(process.pid, signal.SIGKILL)
    status = 'timeout'
with open('/work/workspace/build/status', 'w') as file:
    file.write(str(status))
sys.exit(124 if status == 'timeout' else status != 0)
