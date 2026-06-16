#!/bin/bash

# ============================================================================
# Backup Script - savchenko_homework_module6
# ============================================================================
# Purpose: Create a timestamped tar.gz archive of log files with protection
#          against parallel execution using lock files
# Author: Savchenko Maksym
# ============================================================================

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Lock file location
LOCK_FILE="/tmp/backup.lock"

# ============================================================================
# FUNCTION: Display usage information
# ============================================================================
usage() {
    echo "Usage: ./backup.sh <logs_directory> <backup_directory>"
    echo ""
    echo "Arguments:"
    echo "  logs_directory    - Path to the directory containing log files"
    echo "  backup_directory  - Path to the directory where backup will be stored"
    echo ""
    echo "Example:"
    echo "  ./backup.sh /var/log /backup/logs"
}

# ============================================================================
# STEP 1: Validate Arguments
# ============================================================================

# Check if exactly 2 arguments are provided
if [ $# -ne 2 ]; then
    echo -e "${RED}Error: Invalid number of arguments${NC}"
    usage
    exit 1
fi

LOGS_DIR="$1"
BACKUP_DIR="$2"

# Check if both arguments are existing directories
if [ ! -d "$LOGS_DIR" ]; then
    echo -e "${RED}Error: Logs directory does not exist: $LOGS_DIR${NC}"
    usage
    exit 1
fi

if [ ! -d "$BACKUP_DIR" ]; then
    echo -e "${RED}Error: Backup directory does not exist: $BACKUP_DIR${NC}"
    usage
    exit 1
fi

# ============================================================================
# STEP 2: Protect Against Parallel Execution
# ============================================================================

# Check if backup is already running (lock file exists)
if [ -f "$LOCK_FILE" ]; then
    echo -e "${YELLOW}Backup already running${NC}"
    exit 0
fi

# Create lock file
touch "$LOCK_FILE"

# Set trap to remove lock file on script exit
trap "rm -f $LOCK_FILE" EXIT

# ============================================================================
# STEP 3: Create Archive with Timestamp
# ============================================================================

# Generate timestamp in YYYY-MM-DD_HH-MM format
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M")

# Create archive filename
ARCHIVE_NAME="logs_backup_${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="${BACKUP_DIR}/${ARCHIVE_NAME}"

# Display backup process information
echo -e "${YELLOW}Starting backup process...${NC}"
echo "Logs directory:   $LOGS_DIR"
echo "Backup directory: $BACKUP_DIR"
echo "Archive name:     $ARCHIVE_NAME"
echo ""

# ============================================================================
# STEP 4: Execute Backup and Verify Result
# ============================================================================

# Create the tar.gz archive
# -C: Change to directory before archiving
# -z: Compress with gzip
# -f: Write to file
# -v: Verbose output (shows files being archived)
if tar -C "$(dirname "$LOGS_DIR")" -czf "$ARCHIVE_PATH" "$(basename "$LOGS_DIR")" 2>/dev/null; then
    # Backup succeeded - display success message
    echo -e "${GREEN}Backup created: $ARCHIVE_PATH${NC}"
    
    # Display archive information
    if [ -f "$ARCHIVE_PATH" ]; then
        FILE_SIZE=$(du -h "$ARCHIVE_PATH" | cut -f1)
        echo -e "${GREEN}Archive size: $FILE_SIZE${NC}"
    fi
    
    exit 0
else
    # Backup failed - display error message and exit with code 2
    echo -e "${RED}Backup failed${NC}"
    exit 2
fi
