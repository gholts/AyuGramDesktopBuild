set -uo pipefail
sudo rm -rf /opt/hostedtoolcache /usr/share/swift /usr/share/dotnet /usr/share/miniconda \
  /usr/local/julia* /usr/local/lib/android /usr/local/share/powershell /usr/local/share/chromium \
  /usr/lib/jvm /usr/lib/llvm-* /usr/lib/google-cloud-sdk /opt/az /opt/ghc /opt/microsoft /home/linuxbrew
sudo docker system prune -af >/dev/null 2>&1
sudo du -xh --max-depth=2 / 2>/dev/null | sort -rh | head -25
df -h
