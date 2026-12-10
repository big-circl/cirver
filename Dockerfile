FROM maven:3.10.2-eclipse-temurin-27 AS build
WORKDIR /data

COPY pom.xml .
COPY cirver-app/pom.xml cirver-app/pom.xml
COPY cirver-core/pom.xml cirver-core/pom.xml
COPY system-webserver/pom.xml system-webserver/pom.xml
COPY system-wilp2p/pom.xml system-wilp2p/pom.xml
RUN --mount=type=cache,target=/root/.m2 mvn dependency:go-offline -B

COPY cirver-app/src cirver-app/src
COPY cirver-core/src cirver-core/src
COPY system-webserver/src system-webserver/src
COPY system-wilp2p/src system-wilp2p/src
RUN --mount=type=cache,target=/root/.m2 mvn clean package -pl cirver-app -am -Dskiptests -B

FROM eclipse-temurin:27-jre
WORKDIR /data

COPY --from=build /app/cirver-app/target/*.jar app.jar
COPY --from=build /app/cirver-app/target/dependency dependency

EXPOSE 8880
ENTRYPOINT ["java", \
            "--module-path /data/app.jar:/data/dependency", \
            "--module circle.big.cirver.app/circle.big.cirver.app.Initializer"]