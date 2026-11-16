FROM debian:bookworm-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends bash awk grep && \
    rm -rf /var/lib/apt/lists/*

RUN useradd -m loguser
USER loguser
WORKDIR /home/loguser

COPY logtool.sh .
ENTRYPOINT ["bash", "logtool.sh"]
