# Étape 1 : build du WAR
FROM eclipse-temurin:25-jdk AS build
WORKDIR /build

# Copie du wrapper Maven et du pom d'abord (cache des dépendances)
COPY ["Code source/mvnw", "Code source/pom.xml", "./"]
COPY ["Code source/.mvn", ".mvn"]
RUN chmod +x mvnw && ./mvnw -B dependency:go-offline

# Copie des sources puis build (tests ignorés : ils exigent PostgreSQL)
COPY ["Code source/src", "src"]
RUN ./mvnw -B clean package -DskipTests

# Étape 2 : image d'exécution
FROM eclipse-temurin:25-jre
WORKDIR /app

COPY --from=build /build/target/EventHallManager-0.0.1-SNAPSHOT.war app.war

EXPOSE 8081
ENTRYPOINT ["java", "-jar", "app.war"]
