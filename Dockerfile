
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends fortune-mod fortunes-min cowsay netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

RUN useradd --create-home appuser

WORKDIR /app

COPY wisecow.sh .
RUN chown -R appuser:appuser /app && chmod +x wisecow.sh

USER appuser

EXPOSE 4499

CMD ["./wisecow.sh"]
