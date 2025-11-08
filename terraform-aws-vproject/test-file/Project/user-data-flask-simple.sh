#!/bin/bash
# Deploy Flask app without MySQL dependency for testing

yum update -y
yum install -y python3 python3-pip

# Install Flask only
pip3 install Flask==2.3.0

# Create a simple Flask app (no MySQL, no templates)
cat > /home/ec2-user/app.py << 'FLASKAPP'
from flask import Flask, jsonify
import socket

app = Flask(__name__)

@app.route('/')
def home():
    return jsonify({
        "status": "healthy",
        "message": "Flask app is running!",
        "hostname": socket.gethostname()
    })

@app.route('/health')
def health():
    return "OK", 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=False)
FLASKAPP

# Create systemd service
cat > /etc/systemd/system/flask-app.service << 'EOF'
[Unit]
Description=Flask Application
After=network.target

[Service]
User=root
WorkingDirectory=/home/ec2-user
ExecStart=/usr/bin/python3 /home/ec2-user/app.py
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

# Start Flask service
systemctl daemon-reload
systemctl enable flask-app
systemctl start flask-app

echo "Flask app deployed successfully"
