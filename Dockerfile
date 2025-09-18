# Step 1: Build stage
FROM maven:3.9.6-eclipse-temurin-17 AS build
 
WORKDIR /app
 
COPY pom.xml .
COPY src ./src
 
# Install required libraries for packet capture
RUN apt-get update && \
    apt-get install -y libpcap-dev iproute2 && \
    rm -rf /var/lib/apt/lists/*
 
# Build the application
RUN mvn clean package spring-boot:repackage -DskipTests
 
# Step 2: Runtime stage
FROM eclipse-temurin:17-jdk
 
WORKDIR /app
 
COPY --from=build /app/target/*.jar app.jar
 
# Install runtime dependencies for packet capture
RUN apt-get update && \
    apt-get install -y libpcap-dev iproute2 && \
    rm -rf /var/lib/apt/lists/*
 
EXPOSE 8081
 
ENTRYPOINT ["java", "-jar", "app.jar"]
 
