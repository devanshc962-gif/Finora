FROM maven:3.9.9-eclipse-temurin-17 AS build

WORKDIR /workspace
COPY pom.xml ./
COPY src ./src
RUN mvn -B -DskipTests package

FROM tomcat:10.1-jdk17-temurin

# Render forwards public HTTPS requests to this HTTP port. The valve restores
# the original protocol so the servlet container sees the forwarded HTTPS URL.
RUN rm -rf "$CATALINA_HOME/webapps/"* \
    && sed -i 's/port="8080"/port="10000"/' "$CATALINA_HOME/conf/server.xml" \
    && sed -i '/<Engine name="Catalina"/a\        <Valve className="org.apache.catalina.valves.RemoteIpValve" protocolHeader="X-Forwarded-Proto" />' "$CATALINA_HOME/conf/server.xml"

COPY --from=build /workspace/target/finora.war "$CATALINA_HOME/webapps/finora.war"

EXPOSE 10000
CMD ["catalina.sh", "run"]
