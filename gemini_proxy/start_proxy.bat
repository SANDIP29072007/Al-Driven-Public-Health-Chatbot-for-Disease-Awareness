@echo off
title Swasthya Mitra - Gemini API Proxy
echo Starting Gemini API Proxy Server on Port 8086...
uvicorn main:app --host 0.0.0.0 --port 8086 --reload
