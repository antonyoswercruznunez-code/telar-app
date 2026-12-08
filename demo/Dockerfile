# Imagen de Telar MX en dos etapas: compila con Maven y ejecuta solo el JAR con un JRE.
FROM eclipse-temurin:25-jdk AS build
WORKDIR /app
COPY .mvn .mvn
COPY mvnw pom.xml ./
COPY src src
# Las pruebas ya las ejecuta el workflow de GitHub Actions
RUN bash mvnw --batch-mode --no-transfer-progress -DskipTests package

FROM eclipse-temurin:25-jre
RUN useradd --system --uid 1001 telar && mkdir -p /app/logs && chown telar /app/logs
WORKDIR /app
COPY --from=build /app/target/telar-app.jar app.jar
USER telar
ENV SPRING_PROFILES_ACTIVE=prod \
    LOG_DIR=/app/logs
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=90s --retries=3 \
  CMD curl -fs http://localhost:8080/actuator/health | grep -q '"status":"UP"' || exit 1
ENTRYPOINT ["java", "-jar", "app.jar"]
