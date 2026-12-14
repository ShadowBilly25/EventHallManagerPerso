# Step 1: build the WAR
FROM eclipse-temurin:25-jdk AS build
WORKDIR /build

# Copy Maven wrapper and pom first to cache dependencies
COPY ["Code source/mvnw", "Code source/pom.xml", "./"]
COPY ["Code source/.mvn", ".mvn"]
RUN chmod +x mvnw && ./mvnw -B dependency:go-offline

# Copy sources and build (tests require PostgreSQL)
COPY ["Code source/src", "src"]
RUN ./mvnw -B clean package -DskipTests

# Step 2: runtime image
FROM eclipse-temurin:25-jre
WORKDIR /app

COPY --from=build /build/target/EventHallManager-0.0.1-SNAPSHOT.war app.war

EXPOSE 8081
ENTRYPOINT ["java", "-jar", "app.war"]
