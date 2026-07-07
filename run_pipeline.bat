@echo off
cd /d "%~dp0"

python scripts\01_fetch_osm_roads.py
python scripts\02_generate_mock_data.py
python scripts\03_clean_roads.py
python scripts\04_detect_issues.py
python scripts\05_build_database.py
python scripts\06_generate_map.py
python scripts\07_export_report_tables.py

echo.
echo Pipeline finished. Run run_streamlit.bat and open http://127.0.0.1:8502/
