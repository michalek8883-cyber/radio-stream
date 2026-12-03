FROM python:3.11-slim

RUN apt-get update && apt-get install -y ffmpeg && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY start.sh .
COPY muzyczne.jpg .
RUN chmod +x start.sh

EXPOSE 8080
CMD ["./start.sh"]

