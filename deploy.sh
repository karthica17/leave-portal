#!/bin/bash
set -e
VERSION=$1
cd /home/ubuntu/releases/$VERSION

python3 -m venv venv
venv/bin/pip install -q -r requirements.txt
ln -sfn /home/ubuntu/releases/$VERSION /home/ubuntu/current

sudo tee /etc/systemd/system/leave.service > /dev/null << EOF
[Unit]
Description=Leave Request Portal
After=network.target

[Service]
User=ubuntu
WorkingDirectory=/home/ubuntu/current
Environment=DB_PATH=/home/ubuntu/leave.db
Environment=APP_VERSION=$VERSION
ExecStart=/home/ubuntu/current/venv/bin/gunicorn --threads 4 -b 0.0.0.0:5000 app:app
Restart=always

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable leave
sudo systemctl restart leave
sleep 3
curl -f http://localhost:5000/health
