#!/bin/bash
mkdir -p /app/hls
python3 -m http.server 8080 --directory /app/hls &

ffmpeg -loglevel error -re -loop 1 -framerate 2 -i /app/muzyczne.jpg \
-user_agent "Mozilla/5.0" -i "https://stream3.technologicznie.net/muzyczne_radio_192.mp3?n=47cb0366b9e663ab58de" \
-filter_complex "[0:v]scale=854:480:force_original_aspect_ratio=decrease,pad=854:480:(ow-iw)/2:(oh-ih)/2:white[v]" \
-map "[v]" -map 1:a \
-c:v libx264 -preset ultrafast -tune stillimage -pix_fmt yuv420p -g 4 -b:v 250k -threads 1 \
-c:a aac -b:a 128k \
-f hls -hls_time 4 -hls_list_size 5 -hls_flags delete_segments /app/hls/radio.m3u8



