#!/bin/bash

set -e

echo "===== Starting Airflow Installation ====="

# ── System update ─────────────────────────────
echo "Updating system..."
sudo apt update -y
sudo apt upgrade -y

# ── Install dependencies ──────────────────────
echo "Installing dependencies..."
sudo apt install -y \
  python3 \
  python3-pip \
  python3-venv \
  python3-dev \
  build-essential \
  libpq-dev \
  libssl-dev \
  libffi-dev \
  git \
  curl \
  wget \
  vim \
  net-tools \
  unzip

# ── Create airflow user ───────────────────────
echo "Creating airflow user..."
sudo useradd -m -s /bin/bash airflow || true
sudo mkdir -p /home/airflow
sudo chown airflow:airflow /home/airflow

# ── Set Airflow home ──────────────────────────
export AIRFLOW_HOME=/home/airflow/airflow
echo "export AIRFLOW_HOME=/home/airflow/airflow" | sudo tee -a /home/airflow/.bashrc
echo "export AIRFLOW_HOME=/home/airflow/airflow" | sudo tee -a /etc/environment

# ── Create Python virtualenv ──────────────────
echo "Creating Python virtual environment..."
sudo python3 -m venv /home/airflow/airflow-venv
sudo chown -R airflow:airflow /home/airflow/airflow-venv

# ── Install Apache Airflow ────────────────────
echo "Installing Apache Airflow ${airflow_version}..."
AIRFLOW_VERSION="${airflow_version}"
PYTHON_VERSION="$(python3 --version | cut -d ' ' -f 2 | cut -d '.' -f 1-2)"
CONSTRAINT_URL="https://raw.githubusercontent.com/apache/airflow/constraints-$${AIRFLOW_VERSION}/constraints-$${PYTHON_VERSION}.txt"

sudo -u airflow /home/airflow/airflow-venv/bin/pip install --upgrade pip
sudo -u airflow /home/airflow/airflow-venv/bin/pip install \
  "apache-airflow==$${AIRFLOW_VERSION}" \
  --constraint "$${CONSTRAINT_URL}"

# ── Initialize Airflow database ───────────────
echo "Initializing Airflow database..."
sudo -u airflow bash -c "
  export AIRFLOW_HOME=/home/airflow/airflow
  /home/airflow/airflow-venv/bin/airflow db migrate
"

# ── Create admin user ─────────────────────────
echo "Creating Airflow admin user..."
sudo -u airflow bash -c "
  export AIRFLOW_HOME=/home/airflow/airflow
  /home/airflow/airflow-venv/bin/airflow users create \
    --username admin \
    --password admin123 \
    --firstname Admin \
    --lastname User \
    --role Admin \
    --email admin@airflow.local
"

# ── Create DAGs folder ────────────────────────
sudo mkdir -p /home/airflow/airflow/dags
sudo chown -R airflow:airflow /home/airflow/airflow

# ── Create systemd service for webserver ─────
echo "Creating Airflow webserver systemd service..."
sudo tee /etc/systemd/system/airflow-webserver.service > /dev/null <<EOF
[Unit]
Description=Apache Airflow Webserver
After=network.target

[Service]
Environment="AIRFLOW_HOME=/home/airflow/airflow"
User=airflow
Group=airflow
ExecStart=/home/airflow/airflow-venv/bin/airflow webserver --port 8080
Restart=always
RestartSec=5s
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

# ── Create systemd service for scheduler ─────
echo "Creating Airflow scheduler systemd service..."
sudo tee /etc/systemd/system/airflow-scheduler.service > /dev/null <<EOF
[Unit]
Description=Apache Airflow Scheduler
After=network.target

[Service]
Environment="AIRFLOW_HOME=/home/airflow/airflow"
User=airflow
Group=airflow
ExecStart=/home/airflow/airflow-venv/bin/airflow scheduler
Restart=always
RestartSec=5s
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

# ── Enable and start services ─────────────────
echo "Starting Airflow services..."
sudo systemctl daemon-reload
sudo systemctl enable airflow-webserver airflow-scheduler
sudo systemctl start airflow-webserver airflow-scheduler

echo "===== Airflow Installation Complete ====="
echo "Web UI will be available at: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):8080"
echo "Username: admin | Password: admin123"
