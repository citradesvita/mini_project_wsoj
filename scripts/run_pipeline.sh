#!/bin/bash

set -e

PROJECT_DIR="/home/rayhan/mini_project_wsoj"
PYTHON="$PROJECT_DIR/.venv/bin/python"

echo "===== MEMULAI PIPELINE BMKG ====="

echo "[1/4] Fetch data BMKG..."
bash "$PROJECT_DIR/scripts/fetch_data.sh"

echo "[2/4] Transform data..."
"$PYTHON" "$PROJECT_DIR/scripts/transform_data.py"

echo "[3/4] Validate data..."
"$PYTHON" "$PROJECT_DIR/scripts/validate_data.py"

echo "[4/4] Load ke PostgreSQL..."
"$PYTHON" "$PROJECT_DIR/scripts/load_data.py"

echo "===== PIPELINE BERHASIL ====="
