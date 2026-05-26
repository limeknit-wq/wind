#!/usr/bin/env bash
# FC 고객관리 격리(isolation) 회귀 테스트.
# fc-test1이 등록한 고객을 fc-test2 토큰으로 모든 endpoint에 호출 → 모두 404 또는 silent skip이어야 정상.
#
# 사용법: BASE_URL=http://localhost:8080 ./scripts/test-customer-isolation.sh
# 기본: localhost:8080

set -u
BASE="${BASE_URL:-http://localhost:8080}"
PW="${TEST_PASSWORD:-fnxm2026}"

# ── 유틸 ─────────────────────────────────────────────────────────────
pass=0
fail=0
fail_msgs=()

assert_eq() {
  local label="$1"; local expected="$2"; local actual="$3"
  if [ "$expected" = "$actual" ]; then
    pass=$((pass+1))
    printf "  ✅ %-50s → %s\n" "$label" "$actual"
  else
    fail=$((fail+1))
    fail_msgs+=("$label: expected=$expected, actual=$actual")
    printf "  ❌ %-50s → expected=%s, actual=%s\n" "$label" "$expected" "$actual"
  fi
}

http_code() {
  curl -s -o /dev/null -w "%{http_code}" "$@"
}

login() {
  local id="$1"
  curl -sX POST "$BASE/api/v1/auth/login" \
    -H 'Content-Type: application/json' \
    -d "{\"idUser\":\"$id\",\"password\":\"$PW\"}" \
    | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("token",""))'
}

echo "=== FC 고객관리 격리 회귀 테스트 ==="
echo "BASE: $BASE"

# ── 토큰 ─────────────────────────────────────────────────────────────
T1=$(login fc-test1)
T2=$(login fc-test2)
[ -z "$T1" ] && { echo "fc-test1 로그인 실패"; exit 1; }
[ -z "$T2" ] && { echo "fc-test2 로그인 실패"; exit 1; }
echo "토큰 OK"

# ── fc-test1이 고객 + 접촉이력 1건 등록 ──────────────────────────────
CUST_ID=$(curl -s -X POST "$BASE/api/v1/fc/customers" \
  -H "Authorization: Bearer $T1" -H "Content-Type: application/json" \
  -d '{"name":"격리테스트","phone":"01077778888","birthDate":"1990-01-01","dbTypeCode":"환급금db"}' \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["content"]["id"])')
echo "→ fc-test1가 고객 등록: id=$CUST_ID"

CONTACT_ID=$(curl -s -X POST "$BASE/api/v1/fc/customers/$CUST_ID/contacts" \
  -H "Authorization: Bearer $T1" \
  -F "metadata={\"content\":\"격리테스트 메모\",\"contactType\":\"전화\"};type=application/json" \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["content"]["id"])')
echo "→ fc-test1가 접촉이력 등록: id=$CONTACT_ID"

# ── 시나리오: fc-test2가 접근 시도 (모두 404 or 빈 silent skip) ─────
echo ""
echo "── fc-test2 토큰으로 접근 시도 ──"

# 1) GET 상세
code=$(http_code "$BASE/api/v1/fc/customers/$CUST_ID" -H "Authorization: Bearer $T2")
assert_eq "GET /customers/{id}" "404" "$code"

# 2) PUT 수정
code=$(http_code -X PUT "$BASE/api/v1/fc/customers/$CUST_ID" \
  -H "Authorization: Bearer $T2" -H "Content-Type: application/json" \
  -d '{"name":"hijack","phone":"01000000000","birthDate":"1990-01-01","dbTypeCode":"환급금db"}')
assert_eq "PUT /customers/{id}" "404" "$code"

# 3) DELETE
code=$(http_code -X DELETE "$BASE/api/v1/fc/customers/$CUST_ID" -H "Authorization: Bearer $T2")
assert_eq "DELETE /customers/{id}" "404" "$code"

# 4) PATCH /status
code=$(http_code -X PATCH "$BASE/api/v1/fc/customers/$CUST_ID/status" \
  -H "Authorization: Bearer $T2" -H "Content-Type: application/json" \
  -d '{"progressStatus":"취소"}')
assert_eq "PATCH /customers/{id}/status" "404" "$code"

# 5) PATCH /favorite
code=$(http_code -X PATCH "$BASE/api/v1/fc/customers/$CUST_ID/favorite" -H "Authorization: Bearer $T2")
assert_eq "PATCH /customers/{id}/favorite" "404" "$code"

# 6) GET 접촉이력 목록
code=$(http_code "$BASE/api/v1/fc/customers/$CUST_ID/contacts" -H "Authorization: Bearer $T2")
assert_eq "GET /customers/{id}/contacts" "404" "$code"

# 7) POST 접촉이력 등록
code=$(http_code -X POST "$BASE/api/v1/fc/customers/$CUST_ID/contacts" \
  -H "Authorization: Bearer $T2" \
  -F 'metadata={"content":"hijack"};type=application/json')
assert_eq "POST /customers/{id}/contacts" "404" "$code"

# 8) DELETE 접촉이력
code=$(http_code -X DELETE "$BASE/api/v1/fc/customers/$CUST_ID/contacts/$CONTACT_ID" -H "Authorization: Bearer $T2")
assert_eq "DELETE /customers/{id}/contacts/{contactId}" "404" "$code"

# 9) AI 추천 batch — silent skip (200 + 빈 배열)
ai_resp=$(curl -s -X POST "$BASE/api/v1/fc/customers/ai-recommend" \
  -H "Authorization: Bearer $T2" -H "Content-Type: application/json" \
  -d "{\"customerIds\":[$CUST_ID],\"force\":true}")
ai_count=$(echo "$ai_resp" | python3 -c 'import json,sys; print(len(json.load(sys.stdin)["content"]))')
assert_eq "POST /ai-recommend (다른 FC ID, silent)" "0" "$ai_count"

# 10) 엑셀 다운로드 — fc-test2 다운로드 결과에 격리테스트 고객 포함 안 됨
curl -s -o /tmp/iso_test.xlsx "$BASE/api/v1/fc/customers/excel" -H "Authorization: Bearer $T2"
contains=$(python3 -c "
import openpyxl
wb = openpyxl.load_workbook('/tmp/iso_test.xlsx')
ws = wb['고객']
hit = 0
for r in range(2, ws.max_row + 1):
    if (ws.cell(r,1).value or '') == '격리테스트':
        hit = 1; break
print(hit)
" 2>/dev/null)
assert_eq "GET /excel (fc-test2 결과에 다른 FC 고객 없음)" "0" "$contains"

# ── fc-test1으로 데이터 무결성 확인 (변경 안 됐어야 정상) ────────────
echo ""
echo "── fc-test1 데이터 무결성 ──"
name=$(curl -s "$BASE/api/v1/fc/customers/$CUST_ID" -H "Authorization: Bearer $T1" \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["content"]["name"])')
assert_eq "고객 이름 변경 없음" "격리테스트" "$name"

# ── 정리 ─────────────────────────────────────────────────────────────
curl -s -X DELETE "$BASE/api/v1/fc/customers/$CUST_ID/contacts/$CONTACT_ID" -H "Authorization: Bearer $T1" > /dev/null
curl -s -X DELETE "$BASE/api/v1/fc/customers/$CUST_ID" -H "Authorization: Bearer $T1" > /dev/null
echo "정리 완료"

# ── 결과 ─────────────────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "결과: pass=$pass  fail=$fail"
if [ "$fail" -gt 0 ]; then
  echo "실패 항목:"
  for m in "${fail_msgs[@]}"; do echo "  - $m"; done
  exit 1
fi
echo "✅ 모든 격리 회귀 테스트 통과"
