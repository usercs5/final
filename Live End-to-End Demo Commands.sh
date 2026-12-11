# 1. Poll live data from Open-Meteo Public API & publish to Kafka
curl -s "http://localhost:8081/api/v1/stations/Los%20Angeles/live?lat=34.0522&lon=-118.2437"

# 2. Inject a high-PM2.5 sensor reading to trigger a HIGH hazard alert across Kafka
curl -s -X POST http://localhost:8081/api/v1/readings \\
  -H "Content-Type: application/json" \\
  -d '{"city":"Los Angeles","latitude":34.05,"longitude":-118.24,"pm25":92.4,"pm10":130.0,"temperatureCelsius":29.0}'

# 3. Query citizen alerts delivered asynchronously to citizen-notification-service
curl -s "http://localhost:8083/api/v1/alerts/Los%20Angeles"