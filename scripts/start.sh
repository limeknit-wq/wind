#!/bin/bash
set -e

echo "[start] Fetching secrets from SSM Parameter Store..."

REGION=ap-northeast-2
PREFIX=/megalife/beta

TMP=$(mktemp)
aws ssm get-parameters-by-path \
  --region "$REGION" \
  --path "$PREFIX" \
  --recursive \
  --with-decryption \
  --query 'Parameters[].[Name,Value]' \
  --output text > "$TMP"

while IFS=$'\t' read -r name value; do
  case "$name" in
    "$PREFIX/datasource/url")             export SPRING_DATASOURCE_URL="$value" ;;
    "$PREFIX/datasource/username")        export SPRING_DATASOURCE_USERNAME="$value" ;;
    "$PREFIX/datasource/password")        export SPRING_DATASOURCE_PASSWORD="$value" ;;
    "$PREFIX/aws/s3/access-key")          export AWS_S3_ACCESS_KEY="$value" ;;
    "$PREFIX/aws/s3/secret-key")          export AWS_S3_SECRET_KEY="$value" ;;
    "$PREFIX/ncp/sens/access-key")        export NCP_ACCESS_KEY="$value" ;;
    "$PREFIX/ncp/sens/secret-key")        export NCP_SECRET_KEY="$value" ;;
    "$PREFIX/ncp/sens/service-id")        export NCP_SENS_SERVICE_ID="$value" ;;
    "$PREFIX/ncp/sens/sender-phone")      export NCP_SENS_SENDER="$value" ;;
    "$PREFIX/ncp/bizmsg/service-id")      export NCP_BIZMSG_SERVICE_ID="$value" ;;
    "$PREFIX/ncp/bizmsg/plus-friend-id")  export NCP_BIZMSG_PLUS_FRIEND_ID="$value" ;;
    "$PREFIX/ncp/bizmsg/template-code-survey") export NCP_BIZMSG_TEMPLATE_CODE_SURVEY="$value" ;;
    "$PREFIX/fc/survey/public-base-url")  export FC_SURVEY_PUBLIC_BASE_URL="$value" ;;
    "$PREFIX/codef/client-id")            export FC_CODEF_CLIENT_ID="$value" ;;
    "$PREFIX/codef/client-secret")        export FC_CODEF_CLIENT_SECRET="$value" ;;
    "$PREFIX/codef/public-key")           export FC_CODEF_PUBLIC_KEY="$value" ;;
    "$PREFIX/gemini/api-key")             export FC_GEMINI_API_KEY="$value" ;;
    "$PREFIX/openweather/api-key")        export FC_OPENWEATHER_API_KEY="$value" ;;
    "$PREFIX/maps/juso/confm-key")        export FC_JUSO_CONFM_KEY="$value" ;;
    "$PREFIX/maps/juso/coord-confm-key")  export FC_JUSO_COORD_CONFM_KEY="$value" ;;
    "$PREFIX/maps/kakao/rest-api-key")    export FC_KAKAO_REST_API_KEY="$value" ;;
    "$PREFIX/maps/tmap/app-key")          export FC_TMAP_APP_KEY="$value" ;;
    "$PREFIX/toss/client-key")            export TOSS_CLIENT_KEY="$value" ;;
    "$PREFIX/toss/secret-key")            export TOSS_SECRET_KEY="$value" ;;
    "$PREFIX/toss/webhook-secret-key")    export TOSS_WEBHOOK_SECRET_KEY="$value" ;;
    "$PREFIX/popbill/link-id")            export FC_POPBILL_LINK_ID="$value" ;;
    "$PREFIX/popbill/secret-key")         export FC_POPBILL_SECRET_KEY="$value" ;;
    "$PREFIX/popbill/corp-num")           export FC_POPBILL_CORP_NUM="$value" ;;
    "$PREFIX/popbill/user-id")            export FC_POPBILL_USER_ID="$value" ;;
    "$PREFIX/popbill/webhook-key")        export FC_POPBILL_WEBHOOK_KEY="$value" ;;
    "$PREFIX/popbill/test")               export FC_POPBILL_TEST="$value" ;;
    "$PREFIX/crypto/aes-key")             export FC_CRYPTO_AES_KEY="$value" ;;
  esac
done < "$TMP"
rm -f "$TMP"

echo "[start] Secrets loaded. Starting application..."

cd /home/ec2-user/app

nohup java -Xms512m -Xmx1024m -jar -Dspring.profiles.active=beta app.jar > /home/ec2-user/app/app.log 2>&1 &

echo "[start] Application started with PID: $!"
