# Terminal 1 (Port 8081)
mvn -pl sensor-ingestion-service spring-boot:run

# Terminal 2 (Port 8082)
mvn -pl hazard-analytics-service spring-boot:run

# Terminal 3 (Port 8083)
mvn -pl citizen-notification-service spring-boot:run