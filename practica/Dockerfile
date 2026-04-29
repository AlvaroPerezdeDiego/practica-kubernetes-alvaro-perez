FROM ubuntu:latest
LABEL authors="alvaro"

ENTRYPOINT ["top", "-b"]

FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /src

COPY pom.xml ./
RUN mvn -q -DskipTests dependency:go-offline

COPY src ./src
RUN mvn -q -DskipTests package

FROM eclipse-temurin:21-jre
WORKDIR /app

COPY --from=build /src/target/practica-0.0.1-SNAPSHOT.jar app.jar

ENV SERVER_PORT=5173

EXPOSE 5173

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
