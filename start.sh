#!/bin/bash
mkdir -p /app/hls

python3 -c '
from http.server import HTTPServer, SimpleHTTPRequestHandler
class CORSHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory="/app/hls", **kwargs)
    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        super().end_headers()
HTTPServer(("0.0.0.0", 8080), CORSHandler).serve_forever()
' &

HOST="http://technologicznie.net"
PLIK="/muzyczne_radio_192.mp3"
RADIO_URL="${HOST}${PLIK}"

ffmpeg -loglevel error -re -loop 1 -framerate 10 -i /app/muzyczne.jpg \
-user_agent "Mozilla/5.0" -i "$RADIO_URL" \
-filter_complex "[0:v]scale=854:480:force_original_aspect_ratio=decrease,pad=854:480:(ow-iw)/2:(oh-ih)/2:white[v]" \
-map "[v]" -map 1:a \
-c:v libx264 -profile:v main -level 3.1 -preset ultrafast -tune stillimage -pix_fmt yuv420p -g 20 -b:v 250k -threads 1 \
-c:a aac -b:a 128k \
-f hls -hls_time 4 -hls_list_size 5 -hls_flags delete_segments /app/hls/radio.m3u8
