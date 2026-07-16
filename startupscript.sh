#!/bin/bash

set -euxo pipefail

# Send script output to a separate log file
exec > >(tee -a /var/log/my-startup-script.log) 2>&1

echo "Startup script started at $(date)"

# Wait briefly for networking and package repositories
sleep 10

# Update package metadata
export DEBIAN_FRONTEND=noninteractive
apt-get update -y

# Install Nginx
apt-get install -y nginx

# Create a sample webpage
cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>GCP Startup Script Demo</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            text-align: center;
            margin-top: 100px;
        }

        h1 {
            color: #1a73e8;
        }
    </style>
</head>
<body>
    <h1>Startup script executed successfully!</h1>
    <p>This page is served by Nginx on a Google Compute Engine VM.</p>
    <p>Hostname: HOSTNAME_PLACEHOLDER</p>
</body>
</html>
EOF

# Replace placeholder with actual hostname
sed -i "s/HOSTNAME_PLACEHOLDER/$(hostname)/g" /var/www/html/index.html

# Enable and start Nginx
systemctl enable nginx
systemctl restart nginx

# Create a success marker
touch /var/log/startup-script-success

echo "Startup script completed successfully at $(date)"
