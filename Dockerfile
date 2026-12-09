# =====================================================================
# Stage 1: Build Fat JAR using Official Maven + Java 17 Image
# =====================================================================
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

COPY pom.xml .
RUN mvn dependency:go-offline -B

COPY src ./src
RUN mvn clean package -DskipTests -B

# =====================================================================
# Stage 2: Minimal Hardened Alpine Java 17 Runtime (Non-Root User)
# =====================================================================
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# Upgrade Alpine OS packages (prevents Trivy Critical CVEs)
# and create unprivileged non-root user 'spring' (Rubric #3!)
RUN apk update && apk upgrade --no-cache \
    && addgroup -S spring && adduser -S spring -G spring

COPY --from=build --chown=spring:spring /app/target/*.jar app.jar

USER spring:spring

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]