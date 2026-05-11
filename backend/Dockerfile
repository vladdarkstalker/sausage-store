FROM maven:3.9-eclipse-temurin-17 AS builder
ARG VERSION=${VERSION}
WORKDIR /usr/src/app
COPY pom.xml .
COPY src ./src
RUN mvn package -Dversion.application=${VERSION} -DskipTests
FROM eclipse-temurin:17-jre-alpine
ARG VERSION=${VERSION}
WORKDIR /app
RUN apk add --no-cache curl
RUN addgroup -S jaruser \
    && adduser -S -s /bin/false -G jaruser jaruser
RUN mkdir -p /tmp/reports /tmp/logs \
    && chown -R jaruser:jaruser /tmp/reports /tmp/logs
COPY --from=builder /usr/src/app/target/*.jar ./sausage-store.jar
EXPOSE 8080
USER jaruser
ENTRYPOINT ["java", "-Dmyserver.bindPort=8080", "-jar", "/app/sausage-store.jar"]
