#!/bin/bash
set -e
git add .

git commit -s -m "update $(date +%Y%m%d)"

git push
