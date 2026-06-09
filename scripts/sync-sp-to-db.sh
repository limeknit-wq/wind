#!/bin/bash
# ═══════════════════════════════════════════════════════════════
#  sync-sp-to-db.sh
#  로컬 sp/ 디렉토리의 SQL 파일을 DB에 동기화 (CREATE → ALTER)
#
#  사용법:
#    ./scripts/sync-sp-to-db.sh              # CJLIFE 관련 SP/함수 동기화 (기본)
#    ./scripts/sync-sp-to-db.sh --all        # sp/ 디렉토리 전체 동기화
#    ./scripts/sync-sp-to-db.sh --dry-run    # 실제 실행 없이 대상 목록만 출력
# ═══════════════════════════════════════════════════════════════
set -euo pipefail

# ── DB 접속 정보 ──
DB_SERVER="beta-mssql-web.c74aeios2tah.ap-northeast-2.rds.amazonaws.com,1433"
DB_NAME="mega2014"
DB_USER="admin"
DB_PASS="11111111"

# ── 경로 ──
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SP_DIR="$PROJECT_ROOT/module-0-common/src/main/java/com/appdoggaebi/megaliferootback/common/testEntity/sp"

# ── 인자 파싱 ──
DRY_RUN=false
FILTER="CJLIFE"  # 기본: CJLIFE 관련 SP/함수만 동기화
for arg in "$@"; do
    if [ "$arg" = "--dry-run" ]; then
        DRY_RUN=true
    elif [ "$arg" = "--all" ]; then
        FILTER=""
    else
        FILTER="$arg"
    fi
done

# ── BACKUP 파일 제외 + 테이블 DDL 제외 ──
SKIP_PATTERNS=("BACKUP" "TEST_환수패널티_제외")

should_skip() {
    local fname="$1"
    for pat in "${SKIP_PATTERNS[@]}"; do
        if [[ "$fname" == *"$pat"* ]]; then
            return 0
        fi
    done
    return 1
}

# ── sqlcmd 또는 python3 확인 ──
if command -v sqlcmd &>/dev/null; then
    USE_SQLCMD=true
elif command -v python3 &>/dev/null; then
    USE_SQLCMD=false
    # pyodbc 확인
    if ! python3 -c "import pyodbc" 2>/dev/null; then
        echo "❌ python3은 있지만 pyodbc가 없습니다. 설치: pip3 install pyodbc"
        exit 1
    fi
else
    echo "❌ sqlcmd 또는 python3(+pyodbc)가 필요합니다."
    exit 1
fi

echo "═══════════════════════════════════════════════════"
echo "  SP 동기화: 로컬 → DB"
echo "  DB: $DB_SERVER / $DB_NAME"
echo "  SP 디렉토리: $SP_DIR"
[ -n "$FILTER" ] && echo "  필터: *${FILTER}*"
$DRY_RUN && echo "  모드: DRY-RUN (실행 안 함)"
echo "═══════════════════════════════════════════════════"
echo ""

SUCCESS=0
FAIL=0
SKIP=0

for sqlfile in "$SP_DIR"/*.sql; do
    fname="$(basename "$sqlfile")"

    # BACKUP/테이블 파일 스킵
    if should_skip "$fname"; then
        echo "⏭  SKIP (제외패턴): $fname"
        SKIP=$((SKIP + 1))
        continue
    fi

    # 필터 적용
    if [ -n "$FILTER" ] && [[ "$fname" != *"$FILTER"* ]]; then
        continue
    fi

    # SQL 파일 내 CREATE 타입 감지
    OBJ_TYPE=$(grep -i -oE 'CREATE\s+(PROCEDURE|FUNCTION|proc)\b' "$sqlfile" | head -1 | tr '[:lower:]' '[:upper:]' || true)

    if [ -z "$OBJ_TYPE" ]; then
        echo "⏭  SKIP (CREATE문 없음): $fname"
        SKIP=$((SKIP + 1))
        continue
    fi

    # proc → PROCEDURE 정규화
    OBJ_TYPE=$(echo "$OBJ_TYPE" | sed 's/PROC$/PROCEDURE/')

    echo -n "🔄 $fname ($OBJ_TYPE) ... "

    if $DRY_RUN; then
        echo "DRY-RUN"
        SUCCESS=$((SUCCESS + 1))
        continue
    fi

    # python3+pyodbc 방식
    if ! $USE_SQLCMD; then
        RESULT=$(python3 << PYEOF
import pyodbc, re, sys

try:
    conn = pyodbc.connect(
        'DRIVER={ODBC Driver 18 for SQL Server};'
        'SERVER=${DB_SERVER};DATABASE=${DB_NAME};'
        'UID=${DB_USER};PWD=${DB_PASS};'
        'TrustServerCertificate=yes;Encrypt=yes;',
        autocommit=True
    )
    cursor = conn.cursor()

    with open('${sqlfile}', 'r', encoding='utf-8') as f:
        sql = f.read()

    # BOM 제거
    sql = sql.lstrip('\ufeff')
    # "(1 row affected)" 트레일러 제거
    sql = re.sub(r'\n*\(1 row affected\)\s*$', '', sql)

    # CREATE → ALTER 변환 (주석 뒤에 CREATE가 오는 경우도 처리)
    alter_sql = re.sub(
        r'(?i)\bCREATE\s+(PROCEDURE|FUNCTION|proc)\b',
        r'ALTER \1',
        sql.strip(),
        count=1
    )
    # proc → PROCEDURE 정규화 (ALTER proc → ALTER PROCEDURE)
    alter_sql = re.sub(r'(?i)\bALTER\s+proc\b', 'ALTER PROCEDURE', alter_sql)

    cursor.execute(alter_sql)
    conn.close()
    print("OK")
except Exception as e:
    print(f"FAIL: {e}", file=sys.stderr)
    sys.exit(1)
PYEOF
        )

        if [ $? -eq 0 ]; then
            echo "✅ 성공"
            SUCCESS=$((SUCCESS + 1))
        else
            echo "❌ 실패"
            FAIL=$((FAIL + 1))
        fi
    else
        # sqlcmd 방식 (SQL 파일을 임시파일에 ALTER로 변환 후 실행)
        TMPFILE=$(mktemp /tmp/sp_alter_XXXXXX.sql)
        # BOM 제거 + CREATE→ALTER
        python3 -c "
import re
with open('${sqlfile}', 'r', encoding='utf-8') as f:
    sql = f.read().lstrip('\ufeff')
sql = re.sub(r'\n*\(1 row affected\)\s*$', '', sql)
sql = re.sub(r'(?i)\bCREATE\s+(PROCEDURE|FUNCTION|proc)\b', r'ALTER \1', sql.strip(), count=1)
sql = re.sub(r'(?i)\bALTER\s+proc\b', 'ALTER PROCEDURE', sql)
with open('${TMPFILE}', 'w', encoding='utf-8') as f:
    f.write(sql)
"
        if sqlcmd -S "$DB_SERVER" -d "$DB_NAME" -U "$DB_USER" -P "$DB_PASS" \
                  -C -i "$TMPFILE" -b 2>/dev/null; then
            echo "✅ 성공"
            SUCCESS=$((SUCCESS + 1))
        else
            echo "❌ 실패"
            FAIL=$((FAIL + 1))
        fi
        rm -f "$TMPFILE"
    fi
done

echo ""
echo "═══════════════════════════════════════════════════"
echo "  결과: ✅ ${SUCCESS}개 성공, ❌ ${FAIL}개 실패, ⏭ ${SKIP}개 스킵"
echo "═══════════════════════════════════════════════════"

[ "$FAIL" -gt 0 ] && exit 1
exit 0
