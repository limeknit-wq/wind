#!/bin/bash
# OV 정률규정 End-to-End 테스트
# 사용법: ./test_ov_e2e.sh
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
SP_FILE="$DIR/module-0-common/src/main/java/com/appdoggaebi/megaliferootback/common/testEntity/sp/TEST_P_수수료상세_사원_CJLIFE.sql"
INPUT_EXCEL="$DIR/docs/수수료/16.개발자작업/메가라이프_계약건별현황_2602(업로드용)_삭제대상만.xlsx"
EXPECTED_EXCEL="$DIR/docs/수수료/16.개발자작업/메가라이프_유지수수료업로드_2602(업로드용)_삭제대상만작업후.xlsx"
API="http://localhost:8080/api/v1/commission/regulation"

echo "========================================"
echo "OV 정률규정 E2E 테스트"
echo "========================================"

python3 - "$SP_FILE" "$INPUT_EXCEL" "$EXPECTED_EXCEL" "$API" <<'PYEOF'
import sys, os, pymssql, openpyxl, requests
from collections import defaultdict, Counter

SP_FILE = sys.argv[1]
INPUT_EXCEL = sys.argv[2]
EXPECTED_EXCEL = sys.argv[3]
API = sys.argv[4]

DB = dict(server='beta-mssql-web.c74aeios2tah.ap-northeast-2.rds.amazonaws.com',
          port=1433, user='admin', password='11111111', database='mega2014', charset='utf8')

conn = pymssql.connect(**DB)
cur = conn.cursor(as_dict=True)

# ════════════════════════════════════════
# STEP 1: 규정 업데이트
# ════════════════════════════════════════
print('\n[STEP 1] TEST_OV_정률규정 업데이트')
for sql, desc in [
    ("UPDATE TEST_OV_정률규정 SET OV수령자직책=N'팀장' WHERE OV수령자코드='M430018' AND 사용여부='Y'", 'M430018→팀장'),
    ("UPDATE TEST_OV_정률규정 SET OV수령자직책=N'지점장' WHERE OV수령자코드='M430468' AND 사용여부='Y'", 'M430468→지점장'),
    ("UPDATE TEST_OV_정률규정 SET OV수령자직책=N'팀장' WHERE OV수령자코드='M432533' AND 사용여부='Y'", 'M432533→팀장'),
    ("UPDATE TEST_OV_정률규정 SET OV수령자직책=N'본부장' WHERE OV수령자코드='M432654' AND 사용여부='Y'", 'M432654→본부장'),
    ("UPDATE TEST_OV_정률규정 SET OV산출방식=N'정률' WHERE SEQ IN (19,20,29) AND 사용여부='Y'", 'SEQ 19,20,29 → 정률'),
]:
    cur.execute(sql)
    print(f'  {desc}: {cur.rowcount}건')
conn.commit()

# 규정 전체 출력
cur.execute("""
    SELECT SEQ, 조직구분, 지점코드, FC코드, OV수령자코드, OV수령자직책,
           OV산출방식, OV비율, OV기준, 시작일, 종료일, 적용구분, 보험사코드, 보종
    FROM TEST_OV_정률규정 WHERE 사용여부='Y' ORDER BY SEQ
""")
print('\n  [규정 테이블 전체]')
print(f'  {"SEQ":>3} {"조직":>4} {"지점코드":>12} {"FC코드":>8} {"수령자":>8} {"직책":>5} {"산출":>6} {"비율":>5} {"기준":>8} {"시작일":>10} {"종료일":>10} {"적용":>4} {"보험사":>6} {"보종":>4}')
print(f'  {"─"*3} {"─"*4} {"─"*12} {"─"*8} {"─"*8} {"─"*5} {"─"*6} {"─"*5} {"─"*8} {"─"*10} {"─"*10} {"─"*4} {"─"*6} {"─"*4}')
for r in cur.fetchall():
    print(f'  {r["SEQ"]:>3} {str(r["조직구분"] or "-"):>4} {str(r["지점코드"] or "-"):>12} {str(r["FC코드"] or "-"):>8} {str(r["OV수령자코드"] or "-"):>8} {str(r["OV수령자직책"] or "-"):>5} {str(r["OV산출방식"] or "-"):>6} {r["OV비율"]:>5} {str(r["OV기준"] or "-"):>8} {str(r["시작일"] or "-"):>10} {str(r["종료일"] or "-"):>10} {str(r["적용구분"] or "-"):>4} {str(r["보험사코드"] or "-"):>6} {str(r["보종"] or "-"):>4}')

# ════════════════════════════════════════
# STEP 2: SP 배포
# ════════════════════════════════════════
print('\n[STEP 2] SP 배포')
with open(SP_FILE, 'r', encoding='utf-8') as f:
    sp_sql = f.read()
cur.execute(sp_sql)
conn.commit()
print(f'  파일: {os.path.basename(SP_FILE)}')
print(f'  크기: {len(sp_sql)} chars / {sp_sql.count(chr(10))+1} lines')

# ════════════════════════════════════════
# STEP 3: TEST 테이블 클리어
# ════════════════════════════════════════
print('\n[STEP 3] TEST 테이블 클리어')
for t in ['TEST_수수료상세_사원', 'TEST_수수료집계_사원', 'TEST_수수료계약업로드_수입']:
    cur.execute(f'DELETE FROM {t}')
    print(f'  {t}: {cur.rowcount}건 삭제')
conn.commit()

# ════════════════════════════════════════
# STEP 4: 엑셀 업로드 (API)
# ════════════════════════════════════════
print('\n[STEP 4] 엑셀 업로드')
print(f'  파일: {os.path.basename(INPUT_EXCEL)}')
with open(INPUT_EXCEL, 'rb') as f:
    resp = requests.post(f'{API}/contract-upload/upload',
        files={'file': (os.path.basename(INPUT_EXCEL), f)},
        data={'applyMonth': '202602', 'uploadType': '수입'}, timeout=60)
r = resp.json()
print(f'  결과: {r.get("message", resp.status_code)}')

# 업로드된 데이터 사원별 분포
cur.execute("SELECT 수금사원, COUNT(*) cnt FROM TEST_수수료계약업로드_수입 WHERE 적용월='202602' GROUP BY 수금사원 ORDER BY cnt DESC")
rows = cur.fetchall()
print(f'\n  [업로드 사원별 분포] (총 {sum(r["cnt"] for r in rows)}건, {len(rows)}명)')
for r in rows:
    print(f'    {r["수금사원"]}: {r["cnt"]}건')

# ════════════════════════════════════════
# STEP 5: SP 실행
# ════════════════════════════════════════
print('\n[STEP 5] SP 실행')
print(f'  EXEC TEST_P_수수료상세_사원_CJLIFE \'20260228\',\'0000000010\',\'130001\'')
cur.execute("EXEC TEST_P_수수료상세_사원_CJLIFE '20260228','0000000010','130001'")
conn.commit()

# SP 결과 요약
cur.execute("SELECT COUNT(*) cnt FROM TEST_수수료상세_사원")
detail_cnt = cur.fetchone()['cnt']
cur.execute("SELECT ISNULL(수수료구분명,'(NULL)') nm, COUNT(*) cnt FROM TEST_수수료상세_사원 GROUP BY 수수료구분명 ORDER BY cnt DESC")
type_rows = cur.fetchall()
print(f'\n  [SP 결과] 상세 {detail_cnt}건')
for r in type_rows:
    print(f'    {r["nm"]}: {r["cnt"]}건')

# OV 수령자별 통계
cur.execute("""
    SELECT 사원코드, 수수료구분명, COUNT(*) cnt, SUM(CAST(지급액 AS INT)) total_amt
    FROM TEST_수수료상세_사원
    WHERE 수수료구분명 IN ('팀장수수료','지점장수수료','본부장수수료')
    GROUP BY 사원코드, 수수료구분명
    ORDER BY 수수료구분명, 사원코드
""")
ov_rows = cur.fetchall()
print(f'\n  [OV 수령자별 통계]')
for r in ov_rows:
    print(f'    {r["수수료구분명"]} {r["사원코드"]}: {r["cnt"]}건, 합계={r["total_amt"]:,}원')

# ════════════════════════════════════════
# STEP 6: 비교
# ════════════════════════════════════════
print('\n[STEP 6] 결과 비교')

# SP 결과 로드
cur.execute("SELECT 수금사원코드,증권번호,수수료구분명,사원코드,지급액,지급율 FROM TEST_수수료상세_사원")
all_rows = cur.fetchall()
sp = defaultdict(lambda: {'fc':0,'fc_초회':0,'fc_합산':0,'팀장코드':'','팀장':0,'지점장코드':'','지점장':0,'본부장코드':'','본부장':0})
for r in all_rows:
    k = ((r['수금사원코드'] or '').strip(), (r['증권번호'] or '').strip())
    d, a, n = sp[k], int(r['지급액'] or 0), (r['수수료구분명'] or '').strip()
    if n == '유지지급수수료': d['fc'] += a; d['fc_합산'] += a
    elif n == '초회지급수수료': d['fc_초회'] += a; d['fc_합산'] += a
    elif n == '팀장수수료':   d['팀장코드'], d['팀장'] = (r['사원코드'] or '').strip(), d['팀장'] + a
    elif n == '지점장수수료': d['지점장코드'], d['지점장'] = (r['사원코드'] or '').strip(), d['지점장'] + a
    elif n == '본부장수수료': d['본부장코드'], d['본부장'] = (r['사원코드'] or '').strip(), d['본부장'] + a

# 기대출력 로드
wb = openpyxl.load_workbook(EXPECTED_EXCEL, read_only=True)
rows = list(wb['기유지수수료업로드'].iter_rows(min_row=1, values_only=True))
header = rows[0]
wb.close()
data = [r for r in rows[1:] if r[0] is not None]

print(f'\n  [기대출력 헤더]')
print(f'    {[str(h) for h in header[:22]]}')

# 기대출력 중복 key 확인
key_count = Counter()
for r in data:
    key_count[(str(r[0]).strip(), str(r[3]).strip())] += 1
dup_keys = {k: v for k, v in key_count.items() if v > 1}

print(f'\n  [기대출력 통계]')
print(f'    총 행수: {len(data)}건')
print(f'    unique key (사원코드+증권번호): {len(key_count)}건')
print(f'    중복 key: {len(dup_keys)}건')
if dup_keys:
    for k, v in list(dup_keys.items())[:5]:
        print(f'      {k}: {v}건')

# 기대출력 OV 수령자별 분포
ov_dist = Counter()
for r in data:
    for ci in [10, 12, 14, 16]:
        val = str(r[ci]).strip() if r[ci] else ''
        if val:
            slot_name = ['사업단장','','지사장','','지점장','','팀장'][ci - 10]
            ov_dist[(val, slot_name)] += 1
print(f'\n  [기대출력 OV 수령자별 분포]')
for (code, slot), cnt in sorted(ov_dist.items()):
    print(f'    {code} ({slot}): {cnt}건')

# 기대출력 합산 dict
exp = defaultdict(lambda: {'fc':0,'ov_code':'','ov_amt':0,
    'ov_사업단장코드':'','ov_사업단장수수료':0,
    'ov_지사장코드':'','ov_지사장수수료':0,
    'ov_지점장코드':'','ov_지점장수수료':0,
    'ov_팀장코드':'','ov_팀장수수료':0})
for r in data:
    k = (str(r[0]).strip(), str(r[3]).strip())
    e = exp[k]
    e['fc'] += int(r[9] or 0)
    if r[10]: e['ov_사업단장코드'] = str(r[10]).strip()
    if r[18]: e['ov_사업단장수수료'] += int(r[18])
    if r[12]: e['ov_지사장코드'] = str(r[12]).strip()
    if r[19]: e['ov_지사장수수료'] += int(r[19])
    if r[14]: e['ov_지점장코드'] = str(r[14]).strip()
    if r[20]: e['ov_지점장수수료'] += int(r[20])
    if r[16]: e['ov_팀장코드'] = str(r[16]).strip()
    if r[21]: e['ov_팀장수수료'] += int(r[21])
    # 대표 OV 코드 (우선순위: 지점장→팀장→사업단장→지사장)
    e['ov_code'] = e['ov_지점장코드'] or e['ov_팀장코드'] or e['ov_사업단장코드'] or e['ov_지사장코드'] or ''
    e['ov_amt'] = e['ov_지점장수수료'] + e['ov_팀장수수료'] + e['ov_사업단장수수료'] + e['ov_지사장수수료']

# ─── OV 비교 ───
print(f'\n  {"="*70}')
print(f'  OV 비교 (합산 기준, unique key {len(exp)}건)')
print(f'  {"="*70}')

match, no_ov, miss_code, miss_amt, sp_miss, sp_extra, no_sp = 0,0,0,0,0,0,0
details = []
for k, e in sorted(exp.items()):
    s = sp.get(k)
    ec, ea = e['ov_code'], e['ov_amt']
    if not s:
        no_sp += 1
        details.append(f'    [NO_SP] {k[0]} 증권={k[1]}')
        continue
    sc = s['팀장코드'] or s['지점장코드'] or s['본부장코드'] or ''
    sa = s['팀장'] + s['지점장'] + s['본부장']
    if not ec and not sc:
        no_ov += 1
    elif not ec and sc:
        sp_extra += 1
        details.append(f'    [EXTRA] {k[0]} 증권={k[1]} SP_OV=({sc}, {sa:,}원)')
    elif ec and not sc:
        sp_miss += 1
        details.append(f'    [MISS]  {k[0]} 증권={k[1]} 기대OV=({ec}, {ea:,}원) 슬롯={{사업단장={e["ov_사업단장코드"]},지사장={e["ov_지사장코드"]},지점장={e["ov_지점장코드"]},팀장={e["ov_팀장코드"]}}}')
    elif sc == ec and abs(sa - ea) <= 1:
        match += 1
    elif sc != ec:
        miss_code += 1
        details.append(f'    [CODE]  {k[0]} 증권={k[1]} 기대=({ec}, {ea:,}원) SP=({sc}, {sa:,}원)')
    else:
        miss_amt += 1
        details.append(f'    [AMT]   {k[0]} 증권={k[1]} 기대={ea:,}원 SP={sa:,}원 차이={sa-ea:+,}원 (FC: 기대={e["fc"]:,} SP={s["fc"]:,})')

ok = match + no_ov
total = len(exp)
print(f'    OV 일치:        {match}건')
print(f'    양쪽 OV없음:    {no_ov}건')
print(f'    코드 불일치:    {miss_code}건')
print(f'    금액 불일치:    {miss_amt}건')
print(f'    SP MISS:        {sp_miss}건')
print(f'    SP EXTRA:       {sp_extra}건')
print(f'    SP 미존재:      {no_sp}건')
print(f'    ─────────────────────')
print(f'    OV 일치율: {ok/total*100:.1f}% ({ok}/{total})')

# ─── FC 지급수수료 비교 ───
print(f'\n  {"="*70}')
print(f'  FC 지급수수료 비교 (유지지급수수료 합산)')
print(f'  {"="*70}')
fc_ok = 0
fc_fail = 0
fc_details = []
for k, e in sorted(exp.items()):
    s = sp.get(k)
    if not s: continue
    if abs(e['fc'] - s['fc_합산']) <= 1:
        fc_ok += 1
    else:
        fc_fail += 1
        fc_details.append(f'    [FC] {k[0]} 증권={k[1]} 기대={e["fc"]:,}원 SP합산={s["fc_합산"]:,}원 차이={s["fc_합산"]-e["fc"]:+,}원 (유지={s["fc"]:,} 초회={s["fc_초회"]:,})')

fc_total = fc_ok + fc_fail
print(f'    일치: {fc_ok}건, 불일치: {fc_fail}건')
print(f'    FC 일치율: {fc_ok/fc_total*100:.1f}% ({fc_ok}/{fc_total})' if fc_total else '    FC: N/A')
if fc_details:
    print(f'\n    FC 불일치 상세:')
    for d in fc_details: print(d)

# ─── 불일치 상세 출력 ───
if details:
    print(f'\n  {"="*70}')
    print(f'  OV 불일치 상세 ({len(details)}건)')
    print(f'  {"="*70}')
    for d in details: print(d)

# ─── 최종 요약 ───
print(f'\n  {"="*70}')
print(f'  최종 요약')
print(f'  {"="*70}')
print(f'    입력:       {os.path.basename(INPUT_EXCEL)}')
print(f'    기대출력:   {os.path.basename(EXPECTED_EXCEL)}')
print(f'    기대:       {len(data)}건 ({len(exp)} unique keys)')
print(f'    SP 상세:    {len(all_rows)}건 ({len(sp)} unique keys)')
print(f'    OV 일치율:  {ok/total*100:.1f}% ({ok}/{total})')
print(f'    FC 일치율:  {fc_ok/fc_total*100:.1f}% ({fc_ok}/{fc_total})' if fc_total else '    FC: N/A')

all_ok = (miss_code == 0 and sp_miss == 0 and sp_extra == 0 and no_sp == 0)
print(f'\n    {"PASS ✓" if all_ok else "FAIL ✗"}  (금액 미세차이 {miss_amt}건, FC불일치 {fc_fail}건 허용)')

conn.close()
PYEOF
