#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== STAGING DATABASE ===${NC}"

echo "STEP 1: Check and remove old containers..."
if [ "$(docker ps -aq -f name=quickbite-db)" ]; then
    docker rm -f quickbite-db > /dev/null 2>&1
    echo -e "${GREEN}Clean old 'quickbite-db' success.${NC}"
else
    echo "'quickbite-db' does not exist."
fi


echo "STEP 2: Check port 5432 on host..."
if lsof -Pi :5432 -sTCP:LISTEN -t >/dev/null ; then
    echo -e "${RED}ERROR: Port 5432 already in used  Docker!${NC}"
    echo -e "${RED}Please close port 5432 before running script.${NC}"
    exit 1
fi
echo "Port 5432 is ready."


echo "STEP 3: Initing new container PostgreSQL..."
docker run -d \
  --name quickbite-db \
  -p 5432:5432 \
  -e POSTGRES_PASSWORD=12345678 \
  postgres:15-alpine > /dev/null

if [ $? -ne 0 ]; then
    echo -e "${RED}Error, can not start container!${NC}"
    exit 1
fi


echo "STEP 4: Checking database status (sleep 5 secconds)..."
sleep 5

if docker exec quickbite-db pg_isready -U postgres >/dev/null 2>&1; then
    echo -e "${GREEN}--------------------------------------------------${NC}"
    echo -e "${GREEN}DATABASE STAGING RUNNING SUCCESS!${NC}"
    echo -e "${GREEN}--------------------------------------------------${NC}"
else
    echo -e "${RED}--------------------------------------------------${NC}"
    echo -e "${RED}FAIL: Database is not starting correctly!${NC}"
    exit 1
fi