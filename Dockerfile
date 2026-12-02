FROM python:3.12-slim

WORKDIR /app
COPY app/ /app/
ENV OUTPUT_DIR=/data/out
ENV PORT=8080
EXPOSE 8080

CMD ["python", "server.py"]
