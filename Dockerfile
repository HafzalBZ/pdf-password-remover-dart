FROM dart:stable
USER root
RUN ! command -v qpdf
WORKDIR /app
COPY . .
RUN dart pub get --offline
CMD ["sh", "test.sh"]
