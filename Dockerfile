# ---------- Build stage ----------
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app

# Cache dependencies first
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

# Build the application
COPY src ./src
RUN mvn -B -DskipTests package

# ---------- Runtime stage ----------
FROM eclipse-temurin:21-jre
WORKDIR /app

# Run the packaged jar (path is fixed by pom.xml)
COPY --from=build /app/target/disaster-management-1.0.0.jar app.jar

# Cloud profile reads DB settings from environment variables
ENV SPRING_PROFILES_ACTIVE=cloud

# Use the container memory limit sensibly on small free tiers
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=70"

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
