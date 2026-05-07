package com.appdoggaebi.megaliferootback.hr.service;

import jakarta.persistence.EntityManager;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

/**
 * 지점별 재적 — 점포별 재적현황 리스트
 * SY_마감_사원마스터 기반, 조직 계층별 재적인원 + 직책별 집계
 *
 * Fiddler TX: 10.metlife/insaorg:BranchM_s
 * 응답 컬럼: 사업단명, 본부명, 지점명, 당월, 전월, 전전월,
 *           사업단장, 본부장, 지점장, FC, 내근, ROW_LEVEL
 *
 * 핵심 분류 로직 (직책 컬럼 기준):
 * - 직책이 영업직책(사업단장/본부장/지점장/팀장/FC 등)인 사원만 재적인원에 포함
 * - 관리직책(사원/주임/대리/과장/차장/부장/이사 등)은 재적인원에서 제외
 * - 영업직책 중 사원구분='임직원'이면 → 내근 컬럼
 * - 영업직책 중 사원구분='영업사원'이면 → 해당 직책 컬럼 (사업단장/본부장/지점장/FC)
 * - 당월/전월/전전월 = 5개 직책 컬럼 합계
 */
@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class BranchEnrollmentService {

    private final EntityManager em;

    /** 재적인원에 포함되는 영업직책 */
    private static final Set<String> COUNTABLE_POSITIONS = Set.of(
            "사업단장", "본부장", "지점장", "지점장(A)", "센터장", "팀장", "팀장(A)", "FC", "FC(리더)");

    /**
     * 점포별 재적현황 조회 — 조직 계층별 집계 (당월/전월/전전월 + 직책별)
     */
    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> getBranchEnrollment(String baseMonth, String storeCode) {
        String prevMonth = calcPrevMonth(baseMonth);
        String prev2Month = calcPrevMonth(prevMonth);

        // 3개월분 사원 데이터 조회 (조직트리 기반) — 직책 컬럼 포함
        String sql =
                "WITH OrgTree AS ( " +
                "    SELECT 점포코드 FROM SY_마감_점포마스터 WHERE 업적년월 = ?1 AND 점포코드 = ?2 " +
                "    UNION ALL " +
                "    SELECT s.점포코드 FROM SY_마감_점포마스터 s " +
                "    INNER JOIN OrgTree t ON s.직상점포코드 = t.점포코드 " +
                "    WHERE s.업적년월 = ?1 " +
                ") " +
                "SELECT m.업적년월, m.사업단, m.사업단명, m.본부, m.본부명, m.지점, m.지점명, m.직책, m.사원구분 " +
                "FROM SY_마감_사원마스터 m " +
                "WHERE m.업적년월 IN (?1, ?3, ?4) " +
                "AND m.직상점포코드 IN (SELECT 점포코드 FROM OrgTree) " +
                "AND m.재직여부 = N'재직' " +
                "OPTION (MAXRECURSION 100)";

        List<Object[]> rows = em.createNativeQuery(sql)
                .setParameter(1, baseMonth)
                .setParameter(2, storeCode)
                .setParameter(3, prevMonth)
                .setParameter(4, prev2Month)
                .getResultList();

        List<EmpRow> empRows = new ArrayList<>();
        for (Object[] r : rows) {
            EmpRow e = new EmpRow();
            e.month = str(r[0]);
            e.buCode = str(r[1]);
            e.buName = str(r[2]);
            e.hqCode = str(r[3]);
            e.hqName = str(r[4]);
            e.brCode = str(r[5]);
            e.brName = str(r[6]);
            e.position = str(r[7]);  // 직책 컬럼
            e.employeeType = str(r[8]);
            empRows.add(e);
        }

        // === 전체 (org filter 없이) — Level 0 ===
        String totalSql =
                "SELECT 업적년월, 직책, 사원구분, COUNT(*) " +
                "FROM SY_마감_사원마스터 " +
                "WHERE 업적년월 IN (?1, ?2, ?3) AND 재직여부 = N'재직' " +
                "GROUP BY 업적년월, 직책, 사원구분";
        List<Object[]> totalRows = em.createNativeQuery(totalSql)
                .setParameter(1, baseMonth)
                .setParameter(2, prevMonth)
                .setParameter(3, prev2Month)
                .getResultList();

        Map<String, int[]> totalByMonth = new LinkedHashMap<>();
        for (String m : List.of(baseMonth, prevMonth, prev2Month)) {
            totalByMonth.put(m, new int[5]);
        }
        for (Object[] tr : totalRows) {
            String month = str(tr[0]);
            String pos = str(tr[1]);
            String empType = str(tr[2]);
            int cnt = ((Number) tr[3]).intValue();
            int[] counts = totalByMonth.get(month);
            if (counts == null) continue;
            classifyPosition(counts, pos, empType, cnt);
        }

        List<Map<String, Object>> result = new ArrayList<>();

        // Level 0: 전체
        int[] curTotal = totalByMonth.getOrDefault(baseMonth, new int[5]);
        int[] prevTotal = totalByMonth.getOrDefault(prevMonth, new int[5]);
        int[] prev2Total = totalByMonth.getOrDefault(prev2Month, new int[5]);
        result.add(buildLevelRow("전체", "", "", curTotal, prevTotal, prev2Total, 0));

        // Level 1: 사업단별
        Map<String, List<EmpRow>> byBu = empRows.stream()
                .collect(Collectors.groupingBy(e -> e.buCode + "|" + e.buName, LinkedHashMap::new, Collectors.toList()));
        for (Map.Entry<String, List<EmpRow>> entry : byBu.entrySet()) {
            String buName = entry.getKey().split("\\|", -1)[1];
            result.add(buildRow(buName, "", "", baseMonth, prevMonth, prev2Month, entry.getValue(), 1));
        }

        // Level 2: 본부별
        Map<String, List<EmpRow>> byHq = empRows.stream()
                .collect(Collectors.groupingBy(e -> e.buCode + "|" + e.buName + "|" + e.hqCode + "|" + e.hqName,
                        LinkedHashMap::new, Collectors.toList()));
        for (Map.Entry<String, List<EmpRow>> entry : byHq.entrySet()) {
            String[] parts = entry.getKey().split("\\|", -1);
            String buName = parts[1];
            String hqName = parts[3];
            if (hqName.isEmpty()) continue;
            result.add(buildRow(buName, hqName, "", baseMonth, prevMonth, prev2Month, entry.getValue(), 2));
        }

        // Level 3: 지점별
        Map<String, List<EmpRow>> byBr = empRows.stream()
                .collect(Collectors.groupingBy(
                        e -> e.buCode + "|" + e.buName + "|" + e.hqCode + "|" + e.hqName + "|" + e.brCode + "|" + e.brName,
                        LinkedHashMap::new, Collectors.toList()));
        for (Map.Entry<String, List<EmpRow>> entry : byBr.entrySet()) {
            String[] parts = entry.getKey().split("\\|", -1);
            String buName = parts[1];
            String hqName = parts[3];
            String brName = parts[5];
            if (brName.isEmpty()) continue;
            result.add(buildRow(buName, hqName, brName, baseMonth, prevMonth, prev2Month, entry.getValue(), 3));
        }

        return result;
    }

    /**
     * 직책/사원구분을 5개 카테고리로 분류
     * counts: [0]=사업단장, [1]=본부장, [2]=지점장, [3]=FC, [4]=내근
     *
     * 분류 규칙:
     * 1. 직책이 영업직책이 아니면 → 재적에서 제외 (어떤 카테고리에도 미포함)
     * 2. 영업직책 중 사원구분='임직원' → 내근
     * 3. 영업직책 중 사원구분='영업사원':
     *    - 사업단장 → 사업단장
     *    - 본부장 → 본부장
     *    - 지점장, 지점장(A), 센터장 → 지점장
     *    - 팀장, 팀장(A), FC, FC(리더) → FC
     */
    private void classifyPosition(int[] counts, String position, String empType, int cnt) {
        if (!COUNTABLE_POSITIONS.contains(position)) {
            return; // 관리직책(사원/주임/대리/과장 등)은 재적에서 제외
        }

        if ("임직원".equals(empType)) {
            counts[4] += cnt; // 내근
            return;
        }

        // 영업사원
        if ("사업단장".equals(position)) {
            counts[0] += cnt;
        } else if ("본부장".equals(position)) {
            counts[1] += cnt;
        } else if ("지점장".equals(position) || "지점장(A)".equals(position) || "센터장".equals(position)) {
            counts[2] += cnt;
        } else {
            // 팀장, 팀장(A), FC, FC(리더) → FC
            counts[3] += cnt;
        }
    }

    private Map<String, Object> buildLevelRow(String buName, String hqName, String brName,
                                               int[] curCounts, int[] prevCounts, int[] prev2Counts, int rowLevel) {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("businessUnitName", buName);
        row.put("headquartersName", hqName);
        row.put("branchName", brName);

        int curSum = curCounts[0] + curCounts[1] + curCounts[2] + curCounts[3] + curCounts[4];
        int prevSum = prevCounts[0] + prevCounts[1] + prevCounts[2] + prevCounts[3] + prevCounts[4];
        int prev2Sum = prev2Counts[0] + prev2Counts[1] + prev2Counts[2] + prev2Counts[3] + prev2Counts[4];

        row.put("currentMonth", curSum);
        row.put("previousMonth", prevSum);
        row.put("twoMonthsAgo", prev2Sum);
        row.put("buHead", curCounts[0]);
        row.put("hqHead", curCounts[1]);
        row.put("branchHead", curCounts[2]);
        row.put("fc", curCounts[3]);
        row.put("officeWorker", curCounts[4]);
        row.put("rowLevel", rowLevel);
        return row;
    }

    private Map<String, Object> buildRow(String buName, String hqName, String brName,
                                         String baseMonth, String prevMonth, String prev2Month,
                                         List<EmpRow> emps, int rowLevel) {
        int[] curCounts = countPositions(emps, baseMonth);
        int[] prevCounts = countPositions(emps, prevMonth);
        int[] prev2Counts = countPositions(emps, prev2Month);
        return buildLevelRow(buName, hqName, brName, curCounts, prevCounts, prev2Counts, rowLevel);
    }

    private int[] countPositions(List<EmpRow> emps, String month) {
        int[] counts = new int[5];
        for (EmpRow e : emps) {
            if (!month.equals(e.month)) continue;
            classifyPosition(counts, e.position, e.employeeType, 1);
        }
        return counts;
    }

    private String calcPrevMonth(String yyyyMM) {
        int y = Integer.parseInt(yyyyMM.substring(0, 4));
        int m = Integer.parseInt(yyyyMM.substring(4, 6));
        if (m == 1) { y--; m = 12; } else { m--; }
        return String.format("%04d%02d", y, m);
    }

    private String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }

    private static class EmpRow {
        String month;
        String buCode;
        String buName;
        String hqCode;
        String hqName;
        String brCode;
        String brName;
        String position;     // 직책 컬럼
        String employeeType; // 사원구분
    }
}
