#!/usr/bin/env bash
set -euo pipefail

loc=$(curl -fsS --max-time 10 https://ipinfo.io/loc)
curl -fsS --max-time 10 "https://api.open-meteo.com/v1/forecast?latitude=${loc%,*}&longitude=${loc#*,}&current=temperature_2m,weather_code,is_day&daily=temperature_2m_max,temperature_2m_min&forecast_days=1&timezone=auto"
