# Etapa de construcción
FROM eclipse-temurin:21-jdk AS build

WORKDIR /app

# Copiar archivos necesarios para Maven
COPY pom.xml .
COPY mvnw .
COPY .mvn .mvn

# Descargar dependencias (cache)
RUN chmod +x mvnw
RUN ./mvnw dependency:go-offline

# Copiar el código fuente
COPY src ./src

# Construir el proyecto
RUN ./mvnw package -DskipTests

# Etapa final
FROM eclipse-temurin:21-jre

WORKDIR /app

ARG PORT
ENV PORT=${PORT}

# Copiar el jar generado
COPY --from=build /app/target/*.jar app.jar

# Crear usuario sin privilegios
RUN useradd runtime
USER runtime

EXPOSE ${PORT}

ENTRYPOINT ["java", "-Dserver.port=${PORT}", "-jar", "app.jar"]
