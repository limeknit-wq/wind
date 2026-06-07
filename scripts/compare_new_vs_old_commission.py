#!/usr/bin/env python3
"""
신규 vs 기존 수수료상세/집계 테이블 비교 스크립트
TEST_수수료상세_사원 vs TEST_수수료상세_사원_기존
TEST_수수료집계_사원 vs TEST_수수료집계_사원_기존

Usage: python3 scripts/compare_new_vs_old_commission.py
"""

import pymssql
import yaml
import os
from collections import defaultdict

# DB 연결
host = 'beta-mssql-web.c74aeios2tah.ap-northeast-2.rds.amazonaws.com'
port = 1433
db = 'mega2014'
user = 'admin'
pwd = '11111111'

conn = pymssql.connect(host, user, pwd, db, port=port)
cursor = conn.cursor(as_dict=True)

PM = '202602'

def section(title):
    print(f"\n{'='*80}")
    print(f"  {title}")
    print(f"{'='*80}")

def run_query(sql, params=None):
    cursor.execute(sql, params or ())
    return cursor.fetchall()

# ============================================================
# 0. 기본 건수 확인
# ============================================================
section("0. 기본 건수 확인")

for tbl in ['TEST_수수료상세_사원', 'TEST_수수료상세_사원_기존', 'TEST_수수료집계_사원', 'TEST_수수료집계_사원_기존']:
    rows = run_query(f"SELECT COUNT(*) as cnt FROM [{tbl}] WHERE 업적년월=%s", (PM,))
    print(f"  {tbl}: {rows[0]['cnt']}건")

# ============================================================
# 1. FC 상세 비교 (사원코드 = 수금사원코드)
# ============================================================
section("1. FC 상세 비교 (사원코드 = 수금사원코드)")

fc_new = run_query("""
    SELECT 사원코드, 증권번호, 회차, 수수료구분명, 제휴사, 상품명,
           납입보험료, 환산보험료, 지급율, 지급액, 기본지급율, 수수료구분, 수수료명
    FROM TEST_수수료상세_사원
    WHERE 업적년월=%s AND 사원코드 = 수금사원코드
    ORDER BY 사원코드, 증권번호, 회차
""", (PM,))

fc_old = run_query("""
    SELECT 사원코드, 증권번호, 회차, 수수료구분명, 제휴사, 상품명,
           납입보험료, 환산보험료, 지급율, 지급액, 기본지급율, 수수료구분, 수수료명
    FROM TEST_수수료상세_사원_기존
    WHERE 업적년월=%s AND 사원코드 = 수금사원코드
    ORDER BY 사원코드, 증권번호, 회차
""", (PM,))

print(f"  신규 FC: {len(fc_new)}건, 기존 FC: {len(fc_old)}건")

# FC key = (사원코드, 증권번호, 회차, 수수료구분명)
def fc_key(r):
    return (r['사원코드'], r['증권번호'], r['회차'], r['수수료구분명'] or '')

fc_new_map = {}
for r in fc_new:
    k = fc_key(r)
    fc_new_map[k] = r

fc_old_map = {}
for r in fc_old:
    k = fc_key(r)
    fc_old_map[k] = r

new_only_fc = set(fc_new_map.keys()) - set(fc_old_map.keys())
old_only_fc = set(fc_old_map.keys()) - set(fc_new_map.keys())
common_fc = set(fc_new_map.keys()) & set(fc_old_map.keys())

print(f"  공통: {len(common_fc)}건, 신규만: {len(new_only_fc)}건, 기존만: {len(old_only_fc)}건")

# FC 금액 차이 분석
fc_diffs = []
compare_fields = ['납입보험료', '환산보험료', '지급율', '지급액', '기본지급율']
for k in common_fc:
    n = fc_new_map[k]
    o = fc_old_map[k]
    diffs = {}
    for f in compare_fields:
        nv = n[f] or 0
        ov = o[f] or 0
        if nv != ov:
            diffs[f] = (ov, nv, nv - ov)
    if diffs:
        fc_diffs.append((k, diffs))

print(f"\n  금액 차이 있는 FC: {len(fc_diffs)}건")

# 사원코드별 FC 지급액 합계 차이
fc_sum_by_emp_new = defaultdict(int)
fc_sum_by_emp_old = defaultdict(int)
for r in fc_new:
    fc_sum_by_emp_new[r['사원코드']] += (r['지급액'] or 0)
for r in fc_old:
    fc_sum_by_emp_old[r['사원코드']] += (r['지급액'] or 0)

all_fc_emps = set(fc_sum_by_emp_new.keys()) | set(fc_sum_by_emp_old.keys())
fc_emp_diffs = []
for emp in sorted(all_fc_emps):
    nv = fc_sum_by_emp_new.get(emp, 0)
    ov = fc_sum_by_emp_old.get(emp, 0)
    if nv != ov:
        fc_emp_diffs.append((emp, ov, nv, nv - ov))

print(f"\n  FC 지급액 합계 차이 사원: {len(fc_emp_diffs)}명")
if fc_emp_diffs:
    print(f"  {'사원코드':<12} {'기존합계':>15} {'신규합계':>15} {'차이':>15}")
    print(f"  {'-'*12} {'-'*15} {'-'*15} {'-'*15}")
    for emp, ov, nv, diff in sorted(fc_emp_diffs, key=lambda x: abs(x[3]), reverse=True):
        print(f"  {emp:<12} {ov:>15,} {nv:>15,} {diff:>+15,}")

# ============================================================
# 2. OV 상세 비교 (사원코드 != 수금사원코드)
# ============================================================
section("2. OV 상세 비교 (사원코드 != 수금사원코드)")

ov_new = run_query("""
    SELECT 사원코드, 수금사원코드, 증권번호, 회차, 수수료구분명,
           납입보험료, 환산보험료, 지급율, 지급액, 기본지급율, 수수료명
    FROM TEST_수수료상세_사원
    WHERE 업적년월=%s AND 사원코드 <> 수금사원코드
    ORDER BY 사원코드, 수금사원코드, 증권번호, 회차
""", (PM,))

ov_old = run_query("""
    SELECT 사원코드, 수금사원코드, 증권번호, 회차, 수수료구분명,
           납입보험료, 환산보험료, 지급율, 지급액, 기본지급율, 수수료명
    FROM TEST_수수료상세_사원_기존
    WHERE 업적년월=%s AND 사원코드 <> 수금사원코드
    ORDER BY 사원코드, 수금사원코드, 증권번호, 회차
""", (PM,))

print(f"  신규 OV: {len(ov_new)}건, 기존 OV: {len(ov_old)}건")

# OV key = (사원코드, 수금사원코드, 증권번호, 회차, 수수료구분명)
def ov_key(r):
    return (r['사원코드'], r['수금사원코드'], r['증권번호'], r['회차'], r['수수료구분명'] or '')

ov_new_map = {}
for r in ov_new:
    k = ov_key(r)
    ov_new_map[k] = r

ov_old_map = {}
for r in ov_old:
    k = ov_key(r)
    ov_old_map[k] = r

new_only_ov = set(ov_new_map.keys()) - set(ov_old_map.keys())
old_only_ov = set(ov_old_map.keys()) - set(ov_new_map.keys())
common_ov = set(ov_new_map.keys()) & set(ov_old_map.keys())

print(f"  공통: {len(common_ov)}건, 신규만: {len(new_only_ov)}건, 기존만: {len(old_only_ov)}건")

# OV 금액 차이 분석
ov_diffs = []
for k in common_ov:
    n = ov_new_map[k]
    o = ov_old_map[k]
    diffs = {}
    for f in compare_fields:
        nv = n[f] or 0
        ov_ = o[f] or 0
        if nv != ov_:
            diffs[f] = (ov_, nv, nv - ov_)
    if diffs:
        ov_diffs.append((k, diffs))

print(f"\n  금액 차이 있는 OV: {len(ov_diffs)}건")

# OV 사원코드별 합계 차이
ov_sum_by_emp_new = defaultdict(int)
ov_sum_by_emp_old = defaultdict(int)
for r in ov_new:
    ov_sum_by_emp_new[r['사원코드']] += (r['지급액'] or 0)
for r in ov_old:
    ov_sum_by_emp_old[r['사원코드']] += (r['지급액'] or 0)

all_ov_emps = set(ov_sum_by_emp_new.keys()) | set(ov_sum_by_emp_old.keys())
ov_emp_diffs = []
for emp in sorted(all_ov_emps):
    nv = ov_sum_by_emp_new.get(emp, 0)
    ov_ = ov_sum_by_emp_old.get(emp, 0)
    if nv != ov_:
        ov_emp_diffs.append((emp, ov_, nv, nv - ov_))

print(f"\n  OV 지급액 합계 차이 사원: {len(ov_emp_diffs)}명")
if ov_emp_diffs:
    print(f"  {'사원코드':<12} {'기존합계':>15} {'신규합계':>15} {'차이':>15}")
    print(f"  {'-'*12} {'-'*15} {'-'*15} {'-'*15}")
    for emp, ov_, nv, diff in sorted(ov_emp_diffs, key=lambda x: abs(x[3]), reverse=True):
        print(f"  {emp:<12} {ov_:>15,} {nv:>15,} {diff:>+15,}")

# ============================================================
# 3. OV 신규만/기존만 있는 행 분석 (정률OV 후보)
# ============================================================
section("3. OV 신규만/기존만 있는 행 분석")

if new_only_ov:
    print(f"\n  [신규만 있는 OV: {len(new_only_ov)}건]")
    # 사원코드별 그룹핑
    new_only_by_emp = defaultdict(list)
    for k in new_only_ov:
        new_only_by_emp[k[0]].append(k)
    for emp in sorted(new_only_by_emp.keys()):
        keys = new_only_by_emp[emp]
        total = sum(ov_new_map[k]['지급액'] or 0 for k in keys)
        sample = ov_new_map[keys[0]]
        print(f"    {emp} ({sample['수수료구분명']}): {len(keys)}건, 합계={total:+,}")

if old_only_ov:
    print(f"\n  [기존만 있는 OV: {len(old_only_ov)}건]")
    old_only_by_emp = defaultdict(list)
    for k in old_only_ov:
        old_only_by_emp[k[0]].append(k)
    for emp in sorted(old_only_by_emp.keys()):
        keys = old_only_by_emp[emp]
        total = sum(ov_old_map[k]['지급액'] or 0 for k in keys)
        sample = ov_old_map[keys[0]]
        print(f"    {emp} ({sample['수수료구분명']}): {len(keys)}건, 합계={total:+,}")

# ============================================================
# 4. 수수료집계 비교
# ============================================================
section("4. 수수료집계_사원 비교")

agg_new = run_query("""
    SELECT 사원코드, 지급구분,
           신계약건수, 신계약보험료, 유지계약건수, 유지계약보험료,
           해약건수, 지급수수료, 환수수수료,
           세전지급액, 소득세, 주민세, 부가세, 세후지급액,
           지급보류액, 보류지급액, 실지급액,
           전월미환수잔액, 당월환수금액, 당월미환수잔액,
           기타지급세전, 기타공제세전, 기타지급세후, 기타공제세후
    FROM TEST_수수료집계_사원
    WHERE 업적년월=%s
    ORDER BY 사원코드, 지급구분
""", (PM,))

agg_old = run_query("""
    SELECT 사원코드, 지급구분,
           신계약건수, 신계약보험료, 유지계약건수, 유지계약보험료,
           해약건수, 지급수수료, 환수수수료,
           세전지급액, 소득세, 주민세, 부가세, 세후지급액,
           지급보류액, 보류지급액, 실지급액,
           전월미환수잔액, 당월환수금액, 당월미환수잔액,
           기타지급세전, 기타공제세전, 기타지급세후, 기타공제세후
    FROM TEST_수수료집계_사원_기존
    WHERE 업적년월=%s
    ORDER BY 사원코드, 지급구분
""", (PM,))

print(f"  신규 집계: {len(agg_new)}건, 기존 집계: {len(agg_old)}건")

def agg_key(r):
    return (r['사원코드'], r['지급구분'] or '')

agg_new_map = {agg_key(r): r for r in agg_new}
agg_old_map = {agg_key(r): r for r in agg_old}

new_only_agg = set(agg_new_map.keys()) - set(agg_old_map.keys())
old_only_agg = set(agg_old_map.keys()) - set(agg_new_map.keys())
common_agg = set(agg_new_map.keys()) & set(agg_old_map.keys())

print(f"  공통: {len(common_agg)}건, 신규만: {len(new_only_agg)}건, 기존만: {len(old_only_agg)}건")

agg_compare_fields = ['지급수수료', '환수수수료', '세전지급액', '세후지급액', '실지급액',
                       '신계약건수', '신계약보험료', '유지계약건수', '유지계약보험료', '해약건수',
                       '소득세', '주민세', '부가세', '지급보류액', '보류지급액',
                       '기타지급세전', '기타공제세전', '기타지급세후', '기타공제세후',
                       '전월미환수잔액', '당월환수금액', '당월미환수잔액']

agg_diffs = []
for k in common_agg:
    n = agg_new_map[k]
    o = agg_old_map[k]
    diffs = {}
    for f in agg_compare_fields:
        nv = n.get(f) or 0
        ov_ = o.get(f) or 0
        if nv != ov_:
            diffs[f] = (ov_, nv, nv - ov_)
    if diffs:
        agg_diffs.append((k, diffs))

print(f"\n  금액 차이 있는 집계: {len(agg_diffs)}건")

if agg_diffs:
    print(f"\n  {'사원코드':<12} {'지급구분':<8} {'필드':<18} {'기존':>15} {'신규':>15} {'차이':>15}")
    print(f"  {'-'*12} {'-'*8} {'-'*18} {'-'*15} {'-'*15} {'-'*15}")
    for (emp, gubun), diffs in sorted(agg_diffs, key=lambda x: x[0]):
        for f, (ov_, nv, diff) in diffs.items():
            print(f"  {emp:<12} {gubun:<8} {f:<18} {ov_:>15,} {nv:>15,} {diff:>+15,}")

# 신규만/기존만 집계
if new_only_agg:
    print(f"\n  [신규만 있는 집계: {len(new_only_agg)}건]")
    for k in sorted(new_only_agg):
        r = agg_new_map[k]
        print(f"    {k[0]} ({k[1]}): 실지급액={r['실지급액'] or 0:,}")

if old_only_agg:
    print(f"\n  [기존만 있는 집계: {len(old_only_agg)}건]")
    for k in sorted(old_only_agg):
        r = agg_old_map[k]
        print(f"    {k[0]} ({k[1]}): 실지급액={r['실지급액'] or 0:,}")

# ============================================================
# 5. 정률OV 규정 매칭 분석
# ============================================================
section("5. 정률OV 규정 매칭 분석")

rules = run_query("SELECT * FROM TEST_OV_정률규정 WHERE 사용여부='Y' ORDER BY SEQ")
print(f"  활성 정률규정: {len(rules)}건")
for r in rules:
    org = r.get('조직구분') or ''
    code = r.get('지점코드') or r.get('FC코드') or ''
    method = r.get('OV산출방식') or ''
    recv = r.get('OV수령자코드') or ''
    recv_title = r.get('OV수령자직책') or ''
    ratio = r.get('OV비율') or 0
    basis = r.get('OV기준') or ''
    print(f"    SEQ {r['SEQ']:>2}: {org:<6} {code:<12} {method:<8} → {recv_title:<6} {recv:<10} {ratio}% ({basis})")

# ============================================================
# 6. 종합 요약
# ============================================================
section("6. 종합 요약")

total_fc_diff = len(fc_emp_diffs)
total_ov_diff = len(ov_emp_diffs)
total_agg_diff = len(agg_diffs)

print(f"  FC 상세 차이 사원: {total_fc_diff}명")
print(f"  OV 상세 차이 사원: {total_ov_diff}명")
print(f"  집계 차이 건: {total_agg_diff}건")
print(f"  신규만 OV: {len(new_only_ov)}건")
print(f"  기존만 OV: {len(old_only_ov)}건")
print(f"  신규만 FC: {len(new_only_fc)}건")
print(f"  기존만 FC: {len(old_only_fc)}건")

# 정률OV 관련 사원코드 추출
rule_receivers = set()
rule_fc_codes = set()
for r in rules:
    if r.get('OV수령자코드'):
        rule_receivers.add(r['OV수령자코드'])
    if r.get('FC코드'):
        rule_fc_codes.add(r['FC코드'])

print(f"\n  정률OV 수령자 코드: {sorted(rule_receivers)}")
print(f"  정률OV FC코드 매칭: {sorted(rule_fc_codes)}")

# OV 차이 중 정률OV 관련 분류
if ov_emp_diffs:
    print(f"\n  --- OV 차이 분류 ---")
    jeongryul_count = 0
    non_jeongryul_count = 0
    for emp, ov_, nv, diff in ov_emp_diffs:
        is_jeongryul = emp in rule_receivers or emp in rule_fc_codes
        label = "★정률" if is_jeongryul else "  차감"
        print(f"    {label} {emp}: 기존={ov_:>12,} 신규={nv:>12,} 차이={diff:>+12,}")
        if is_jeongryul:
            jeongryul_count += 1
        else:
            non_jeongryul_count += 1
    print(f"\n  정률OV 관련: {jeongryul_count}명, 차감OV 전파: {non_jeongryul_count}명")

conn.close()
print(f"\n{'='*80}")
print("  비교 완료")
print(f"{'='*80}")
