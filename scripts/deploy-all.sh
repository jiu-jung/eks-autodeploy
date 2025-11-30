#!/bin/bash

echo "====== 전체 배포 자동화 시작 ======"

source ./00-common-env.sh

./01-build-and-push.sh
./02-generate-manifests.sh
./03-deploy.sh

echo "====== 전체 배포 자동화 완료 ======"