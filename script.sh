#!/bin/bash

#===================================================================
# Script Name: backup_and_mpnitpr.sh
# Description: Automates PostgreSQl
# Author: Hasnain Ahmad Khan (DevOp Engineer)
#======================================================================

#Strict error handling
set -euo pipefail

#-----COnfig------
BACKUP_DIR="/tmp/project_backups"
CONTAINER_NAME="prod_database"
DB_USER="devops_user"
DB_NAME="app_production"
MONITOR_URL="http://localhost:8080"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="${BACKUP_DIR}/{DB_NAME}_backup_${TIMESTAMP}.sql/gz

#Ensure backup directory exists
mkdir -p "${BACKUP_DIR}"

#---- Logging Function ----
log_message() {
	local TYPE="$1"
	local MSG="$2"
	echo "[$(date + '%Y-%m-%d %H:%M:%S')] [${TYPE}] ${MSG}"
}

# ----MAIN EXECUTION ----
log_message "INFO" "Starting automated database backup pipline..."

#1. Check if the traget docker container is running
if ! docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
	log_message "ERROR" "Container '${CONTAINER_NAME}' is not running."
	curl -s -X POST -d "status=failed&reason=container_down" "${MONITOR_URL}/report" || true
	exit 1
fi

log_message "INFO" "Streaming database dump from ${CONTAINER_NAME}.."
if docker exec -t "${CONTAINER_NAME}" pg_dump -U "${DB_USER}" "${DB_NAME}" | gzip > "${BACKUP_FILE}"; then

	BACKUP_SIZE=$(du -sh "${BACKUP_FILE}" | awk '{print $1}')
	log_message "SUCCESS" "BACKUP created:" ${BACKUP_FILE} (${BACKUP_SIZE})"

	log_message "INFO" "Cleaning up"
	find "${BACKUP_DIR}" -type f -name "*.sql.gz" -mtime +7 -exec rm -f {} \;

	log_message "INFO" "Pushing health metrics"
	curl -s -o /dev/null -w "%{http_code}" -X POST \
		-d "status=success&backup_size=${BACKUP_SIZE}&file=${BACKUP_FILE}"\
		"${MPNITOR_URL}" || log_message "WARN" "Monitoring endpoint"

else
	log_message "ERROR" "Database dump failed"
	exit 1
fi

log_message "INFO" "pipline execution completed"
