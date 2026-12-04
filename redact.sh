#!/usr/bin/env bash
sed -i -E \
 -e 's/1dbd16c6-fcb5-4c73-8278-e97ed6705f52/<TENANT_ID>/g' \
 -e 's/494a8ec2-3659-456b-89d2-b5f9e1c43a78/<SUBSCRIPTION_ID>/g' \
 -e 's/d2cc9c7e-379a-4ca3-b1b9-d4220d05acb0/<APP_ID>/g' \
 -e 's/ZPd8Q~[A-Za-z0-9._~-]+/<CLIENT_SECRET>/g' \
 -e 's/579594ee-d74f-4c6a-bf8e-9e74b5977b09/<MDE_ORG_ID>/g' \
 -e 's/192\.168\.122\.[0-9]+/<GUEST_IP>/g' \
 -e 's/dce-lab-rkos\.[a-z0-9.-]+/<DCE_HOSTNAME>/g' \
 -e 's/[A-Za-z0-9._-]+@[A-Za-z0-9.-]*onmicrosoft\.com/<UPN>/g' \
 "$@"
