# docker-compose.yml

Markdown
# Automated Infrastructure Backup & Monitoring Pipeline

An enterprise-grade automation script designed to safely extract database states from Dockerized workloads, manage data retention lifecycles, and send telemetry data to a centralized monitoring system.

🛠 Tech Stack & Tools
  Scripting Engine: Bash (v4+)
  Containerization: Docker & Docker Compose
  Data Layer: PostgreSQL 15
  Utilities: `gzip`, `curl`, `find`

 Repository Structure
 text

devops-backup-automation/
├── .gitignore
├── README.md
├── docker-compose.yml
└── scripts/
    └── backup_and_monitor.sh 
    
Quick Start & Deployment
Follow these steps to set up and run the backup pipeline on your local machine:

1. Spin up the Mock Infrastructure
2. 
Run the following command to start the PostgreSQL database and the mock monitoring API endpoint in the background:

Bash

docker compose up -d

2. Make the Automation Script Executable
Before running the script, you need to grant execution permissions to it:

Bash

chmod +x scripts/backup_and_monitor.sh

3. Run the Pipeline
Execute the script manually to test the backup and reporting process:

Bash

./scripts/backup_and_monitor.sh

Production Scheduling (Cron)
To automate this pipeline in a production environment, you can schedule it using system cron. To run the backup automatically every day at midnight, add the following entry to your system's crontab:

Bash
/path/to/your/repo/scripts/backup_and_monitor.sh >> /var/log/cron_backup.log 2>&1

Features Implemented

Strict Error Handling: Uses set -euo pipefail to ensure the script stops immediately if any command fails.

Automated Retention: Automatically deletes backups older than 7 days to optimize disk storage.

Telemetry Reporting: Sends real-time success/failure health metrics to a centralized server via curl API requests.
