#!/bin/bash
# Simple Python HTTP server for testing

yum update -y
yum install -y python3

# Create a simple web page
mkdir -p /var/www/html
cat > /var/www/html/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head><title>Flask Test</title></head>
<body>
    <h1>Python Server is Running!</h1>
    <p>This proves the infrastructure works.</p>
</body>
</html>
EOF

# Start Python HTTP server on port 5000
cd /var/www/html
nohup python3 -m http.server 5000 > /var/log/python-server.log 2>&1 &

echo "Python server started on port 5000"
