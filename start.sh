#!/bin/bash
mkdir -p /app/hls
python3 -m http.server 8080 --directory /app/hls &

python3 -c "import urllib.request; req = urllib.request.Request('https://muzyczneradio.pl', headers={'User-Agent': 'Mozilla/5.0'}); open('/app/logo.png', 'wb').write(urllib.request.urlopen(req).read())"

ffmpeg -re -loop 1 -framerate 2 -i /app/logo.png \
-user_agent "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" -i "https://revma.com" \
-filter_complex "[0:v]scale=854:480:force_original_aspect_ratio=decrease,pad=854:480:(ow-iw)/2:(oh-ih)/2:white[v]" \
-map "[v]" -map 1:a \
-c:v libx264 -preset ultrafast -tune stillimage -pix_fmt yuv420p -g 4 -b:v 250k -threads 1 \
-c:a aac -b:a 128k \
-f hls -hls_time 4 -hls_list_size 5 -hls_flags delete_segments /app/hls/radio.m3u8

