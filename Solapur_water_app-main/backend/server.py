from flask import Flask, request, jsonify
import time

app = Flask(__name__)

# Global storage for the latest sensor data
latest_data = {
    "pressure": 0.0,
    "tankLevel": 0.0,
    "flowRate": 0.0,
    "rainfall": 0.0,
    "timestamp": 0
}

@app.route('/sensor-data', methods=['GET'])
def get_sensor_data():
    """Returns the latest sensor data to the Flutter app."""
    return jsonify(latest_data)

@app.route('/sensor-data', methods=['POST'])
def post_sensor_data():
    """Receives sensor data from Wokwi/IoT devices."""
    data = request.json
    if not data:
        return jsonify({"error": "No data received"}), 400
    
    # Update latest data with received values
    latest_data["pressure"] = data.get("pressure", latest_data["pressure"])
    latest_data["tankLevel"] = data.get("tankLevel", latest_data["tankLevel"])
    latest_data["flowRate"] = data.get("flowRate", latest_data["flowRate"])
    latest_data["rainfall"] = data.get("rainfall", latest_data["rainfall"])
    latest_data["timestamp"] = int(time.time())
    
    print(f"Updated Sensor Data: {latest_data}")
    return jsonify({"status": "success", "received": data})

if __name__ == '__main__':
    # Run on all interfaces for network access
    app.run(host='0.0.0.0', port=5000, debug=True)
