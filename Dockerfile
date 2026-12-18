FROM python:3.13-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev
COPY aura.c /src/aura.c
RUN gcc -std=c11 -Wall -Wextra -Werror /src/aura.c -o /src/aura

FROM python:3.13-slim
WORKDIR /app
COPY --from=build /src/aura .
COPY server.py index.html test.sh test-web.sh ./
ENV HOST=0.0.0.0
USER 10001
EXPOSE 8080
CMD ["python3","server.py"]
