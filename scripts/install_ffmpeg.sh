#!/usr/bin/env bash
# Installs ffmpeg + ffprobe into /usr/local/bin. BtbN's "latest" release is rebuilt in place, so its asset
# 404s for a while every day (this broke the Dec 16 2026 runs). Try BtbN, then John Van Sickle's static build,
# then Ubuntu's apt package, so one mirror being down never fails the upload.
set -uo pipefail
cd "$(mktemp -d)"
try() {  # $1 = url; binaries are found wherever the archive puts them
  curl -fsSL --retry 3 --retry-delay 5 "$1" -o ff.tar.xz || return 1
  tar -xf ff.tar.xz || return 1
  local f p; f=$(find . -type f -name ffmpeg -perm -u+x | head -1); p=$(find . -type f -name ffprobe -perm -u+x | head -1)
  [ -n "$f" ] && [ -n "$p" ] || return 1
  sudo install -m 755 "$f" /usr/local/bin/ffmpeg && sudo install -m 755 "$p" /usr/local/bin/ffprobe
}
if try "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz"; then
  echo "ffmpeg: BtbN build"
elif try "https://johnvansickle.com/ffmpeg/releases/ffmpeg-release-amd64-static.tar.xz"; then
  echo "ffmpeg: johnvansickle static build"
else
  echo "ffmpeg: static builds unavailable, using apt"
  sudo apt-get update -qq && sudo apt-get install -y -qq ffmpeg >/dev/null || exit 1
fi
ffmpeg -version | head -1 && ffprobe -version | head -1
