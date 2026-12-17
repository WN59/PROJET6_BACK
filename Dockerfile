# syntax=docker/dockerfile:1

# ---- Build stage: compile and package the executable WAR with Gradle ----
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /workspace

# Wrapper and build scripts first: Gradle and the dependencies are downloaded
# in a layer that stays cached as long as these files do not change.
COPY gradlew settings.gradle build.gradle ./
COPY gradle gradle
RUN ./gradlew --no-daemon dependencies > /dev/null

# Tests are run by the CI pipeline, not during the image build.
COPY src src
RUN ./gradlew --no-daemon bootWar -x test \
    && java -Djarmode=layertools -jar build/libs/workshop-organizer-*.war extract --destination extracted

# ---- Runtime stage: run the application on a JRE ----
FROM eclipse-temurin:21-jre-alpine AS runtime

RUN addgroup -S spring && adduser -S spring -G spring
WORKDIR /app

# Spring Boot layers, from the least to the most frequently changed,
# so that a code change only rebuilds the last layer.
COPY --from=build /workspace/extracted/dependencies/ ./
COPY --from=build /workspace/extracted/spring-boot-loader/ ./
COPY --from=build /workspace/extracted/snapshot-dependencies/ ./
COPY --from=build /workspace/extracted/application/ ./

USER spring
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD wget -q --spider http://127.0.0.1:8080/ || exit 1

# MaxRAMPercentage sizes the heap from the container memory limit.
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "org.springframework.boot.loader.launch.WarLauncher"]
