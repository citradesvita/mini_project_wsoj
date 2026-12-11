#!/bin/bash
set -e
SCRIPT_DIR="$HOME/mini_project_wsoj/scripts"
"$SCRIPT_DIR/fetch_data.sh"
"$SCRIPT_DIR/transform_data.sh"
"$SCRIPT_DIR/generate_dashboard.sh"
"$SCRIPT_DIR/monitor_system.sh"
"$SCRIPT_DIR/backup_data.sh"
