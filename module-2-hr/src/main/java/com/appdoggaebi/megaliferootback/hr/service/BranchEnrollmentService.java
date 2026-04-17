package com.appdoggaebi.megaliferootback.hr.service;

import jakarta.persistence.EntityManager;
import jakarta.persistence.Query;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class BranchEnrollmentService {

    private final EntityManager em;

    /**
     * 지점별 재적 현황 조회
     * - 마감 스냅샷 기반, 조직 필드(사업단/본부/지점/센터/팀) 기반 계층 구성
     * - 당월 사원수 + 직급별(사업단장/본부장/지점장/FC/내근) 분류
     */
    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> getBranchEnrollment(String baseMonth, String storeCode) {
        String prevMonth = calcPrevMonth(baseMonth);
        String prevPrevMonth = calcPrevMonth(prevMonth);

        // 1) 당월 점포 로드: 사업단 코드가 storeCode인 점포들 (사업단 필드 기반)
        List<StoreNode> filteredStores = loadStoresByBusinessUnit(baseMonth, storeCode);
        Set<String> filteredStoreCodes = filteredStores.stream()
                .map(s -> s.storeCode).collect(Collectors.toSet());
        filteredStoreCodes.add(storeCode); // 사업단 자체도 포함

        // 2) 당월 사원 조회 — 사원의 사업단 필드 기준 (재직여부='재직')
        Map<String, List<EmployeeRow>> currentMonthEmps = loadClosingEmployeesByBusinessUnit(baseMonth, storeCode);

        // 3) 전체 행 — 모든 점포 기준 (전월/전전월)
        int totalPrevMonth = countTotalEmployees(prevMonth);
        int totalPrevPrevMonth = countTotalEmployees(prevPrevMonth);
        int companyDangwol = countTotalEmployees(baseMonth);
        int[] companyRanks = classifyTotalEmployees(baseMonth);

        List<Map<String, Object>> result = new ArrayList<>();

        // 전체 행 (ROW_LEVEL 0)
        Map<String, Object> totalRow = new LinkedHashMap<>();
        totalRow.put("사업단명", "전체");
        totalRow.put("사업단", "");
        totalRow.put("본부명", "");
        totalRow.put("본부", "");
        totalRow.put("지점명", "");
        totalRow.put("지점", "");
        totalRow.put("센터명", "");
        totalRow.put("센터", "");
        totalRow.put("팀명", "");
        totalRow.put("팀", "");
        totalRow.put("당월", companyDangwol);
        totalRow.put("전월", totalPrevMonth);
        totalRow.put("전전월", totalPrevPrevMonth);
        totalRow.put("사업단장", companyRanks[0]);
        totalRow.put("본부장", companyRanks[1]);
        totalRow.put("지점장", companyRanks[2]);
        totalRow.put("FC", companyRanks[3]);
        totalRow.put("내근", companyRanks[4]);
        totalRow.put("ROW_LEVEL", 0);
        totalRow.put("점포코드", "0000000000");
        result.add(totalRow);

        // 사업단 행 (ROW_LEVEL 1)
        int sdDangwol = countEmployeesInStores(filteredStoreCodes, currentMonthEmps);
        int[] sdRanks = classifyEmployees(filteredStoreCodes, currentMonthEmps);

        // 사업단 점포명
        String sdName = filteredStores.stream()
                .filter(s -> !s.businessUnitName.isEmpty())
                .map(s -> s.businessUnitName)
                .findFirst().orElse(storeCode);

        Map<String, Object> sdRow = new LinkedHashMap<>();
        sdRow.put("사업단명", sdName);
        sdRow.put("사업단", storeCode);
        sdRow.put("본부명", "");
        sdRow.put("본부", "");
        sdRow.put("지점명", "");
        sdRow.put("지점", "");
        sdRow.put("센터명", "");
        sdRow.put("센터", "");
        sdRow.put("팀명", "");
        sdRow.put("팀", "");
        sdRow.put("당월", sdDangwol);
        sdRow.put("전월", 0);
        sdRow.put("전전월", 0);
        sdRow.put("사업단장", sdRanks[0]);
        sdRow.put("본부장", sdRanks[1]);
        sdRow.put("지점장", sdRanks[2]);
        sdRow.put("FC", sdRanks[3]);
        sdRow.put("내근", sdRanks[4]);
        sdRow.put("ROW_LEVEL", 1);
        sdRow.put("점포코드", storeCode);
        result.add(sdRow);

        // 4) 본부별 그룹핑 (ROW_LEVEL 2)
        Map<String, List<StoreNode>> byHQ = filteredStores.stream()
                .filter(s -> !s.headquartersCode.isEmpty())
                .collect(Collectors.groupingBy(s -> s.headquartersCode, LinkedHashMap::new, Collectors.toList()));

        for (Map.Entry<String, List<StoreNode>> hqEntry : byHQ.entrySet()) {
            String hqCode = hqEntry.getKey();
            List<StoreNode> hqStores = hqEntry.getValue();
            Set<String> hqStoreCodes = hqStores.stream().map(s -> s.storeCode).collect(Collectors.toSet());
            hqStoreCodes.add(hqCode);

            int hqDangwol = countEmployeesInStores(hqStoreCodes, currentMonthEmps);
            int[] hqRanks = classifyEmployees(hqStoreCodes, currentMonthEmps);

            String hqName = hqStores.stream()
                    .filter(s -> !s.headquartersName.isEmpty())
                    .map(s -> s.headquartersName)
                    .findFirst().orElse("");

            Map<String, Object> hqRow = buildRow(sdName, storeCode, hqName, hqCode, "", "", "", "", "", "",
                    hqDangwol, 0, 0, hqRanks, 2, hqCode);
            result.add(hqRow);

            // 지점별 (ROW_LEVEL 3)
            Map<String, List<StoreNode>> byBranch = hqStores.stream()
                    .filter(s -> !s.subBranchCode.isEmpty())
                    .collect(Collectors.groupingBy(s -> s.subBranchCode, LinkedHashMap::new, Collectors.toList()));

            for (Map.Entry<String, List<StoreNode>> brEntry : byBranch.entrySet()) {
                String brCode = brEntry.getKey();
                List<StoreNode> brStores = brEntry.getValue();
                Set<String> brStoreCodes = brStores.stream().map(s -> s.storeCode).collect(Collectors.toSet());
                brStoreCodes.add(brCode);

                int brDangwol = countEmployeesInStores(brStoreCodes, currentMonthEmps);
                int[] brRanks = classifyEmployees(brStoreCodes, currentMonthEmps);

                String brName = brStores.stream()
                        .filter(s -> !s.subBranchName.isEmpty())
                        .map(s -> s.subBranchName)
                        .findFirst().orElse("");

                Map<String, Object> brRow = buildRow(sdName, storeCode, hqName, hqCode, brName, brCode, "", "", "", "",
                        brDangwol, 0, 0, brRanks, 3, brCode);
                result.add(brRow);

                // 센터/팀별 (ROW_LEVEL 4)
                Map<String, List<StoreNode>> byCenter = brStores.stream()
                        .filter(s -> !s.centerCode.isEmpty() && !s.centerCode.equals(brCode))
                        .collect(Collectors.groupingBy(s -> s.centerCode, LinkedHashMap::new, Collectors.toList()));

                for (Map.Entry<String, List<StoreNode>> cEntry : byCenter.entrySet()) {
                    String cCode = cEntry.getKey();
                    List<StoreNode> cStores = cEntry.getValue();
                    Set<String> cStoreCodes = cStores.stream().map(s -> s.storeCode).collect(Collectors.toSet());
                    cStoreCodes.add(cCode);

                    int cDangwol = countEmployeesInStores(cStoreCodes, currentMonthEmps);
                    int[] cRanks = classifyEmployees(cStoreCodes, currentMonthEmps);

                    String cName = cStores.stream()
                            .filter(s -> !s.centerName.isEmpty())
                            .map(s -> s.centerName)
                            .findFirst().orElse("");

                    Map<String, Object> cRow = buildRow(sdName, storeCode, hqName, hqCode, brName, brCode,
                            cName, cCode, "", "",
                            cDangwol, 0, 0, cRanks, 4, cCode);
                    result.add(cRow);
                }
            }
        }

        return result;
    }

    private Map<String, Object> buildRow(String sdName, String sdCode, String hqName, String hqCode,
                                          String brName, String brCode, String cName, String cCode,
                                          String tName, String tCode,
                                          int dangwol, int jeonwol, int jeonjeonwol, int[] ranks,
                                          int level, String storeCode) {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("사업단명", sdName);
        row.put("사업단", sdCode);
        row.put("본부명", hqName);
        row.put("본부", hqCode);
        row.put("지점명", brName);
        row.put("지점", brCode);
        row.put("센터명", cName);
        row.put("센터", cCode);
        row.put("팀명", tName);
        row.put("팀", tCode);
        row.put("당월", dangwol);
        row.put("전월", jeonwol);
        row.put("전전월", jeonjeonwol);
        row.put("사업단장", ranks[0]);
        row.put("본부장", ranks[1]);
        row.put("지점장", ranks[2]);
        row.put("FC", ranks[3]);
        row.put("내근", ranks[4]);
        row.put("ROW_LEVEL", level);
        row.put("점포코드", storeCode);
        return row;
    }

    private int countEmployeesInStores(Set<String> storeCodes, Map<String, List<EmployeeRow>> empsByStore) {
        int count = 0;
        for (String sc : storeCodes) {
            List<EmployeeRow> emps = empsByStore.get(sc);
            if (emps != null) count += emps.size();
        }
        return count;
    }

    /**
     * 직급별 분류: [사업단장, 본부장, 지점장, FC, 내근]
     * - 직급코드 우선: B00=사업단장, C00=본부장, D00=지점장
     * - 나머지: 사원구분='임직원' → 내근, 그 외 → FC
     */
    private int[] classifyEmployees(Set<String> storeCodes, Map<String, List<EmployeeRow>> empsByStore) {
        int[] result = new int[5];
        for (String sc : storeCodes) {
            List<EmployeeRow> emps = empsByStore.get(sc);
            if (emps == null) continue;
            for (EmployeeRow e : emps) {
                String pgc = e.positionGradeCode != null ? e.positionGradeCode : "";
                switch (pgc) {
                    case "B00": result[0]++; break;
                    case "C00": result[1]++; break;
                    case "D00": result[2]++; break;
                    default:
                        if ("임직원".equals(e.employeeType)) result[4]++;
                        else result[3]++;
                        break;
                }
            }
        }
        return result;
    }

    /**
     * 사업단 코드 기반 점포 로드 (BFS 대신 사업단 필드 사용)
     */
    @SuppressWarnings("unchecked")
    private List<StoreNode> loadStoresByBusinessUnit(String month, String businessUnitCode) {
        List<Object[]> rows = em.createNativeQuery(
                "SELECT 점포코드, 직상점포코드, 점포명, 사용여부, " +
                "사업단명, 사업단, 본부명, 본부, 지점명, 지점, 센터명, 센터, 팀명, 팀 " +
                "FROM SY_마감_점포마스터 WHERE 업적년월 = ?1 AND 사업단 = ?2 AND 사용여부 = N'T'")
                .setParameter(1, month)
                .setParameter(2, businessUnitCode)
                .getResultList();

        return rows.stream().map(this::toStoreNode).collect(Collectors.toList());
    }

    /**
     * 디버그: 다양한 필터 조합으로 사원 수 조회
     */
    @SuppressWarnings("unchecked")
    public Map<String, Object> debugFilterCombinations(String month, String businessUnitCode) {
        Map<String, Object> result = new LinkedHashMap<>();

        // 1) 재직여부='재직'
        Number c1 = (Number) em.createNativeQuery(
                "SELECT COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직' AND 사업단 = ?2")
                .setParameter(1, month).setParameter(2, businessUnitCode).getSingleResult();
        result.put("재직여부=재직", c1.intValue());

        // 2) 재직구분명='위촉'
        Number c2 = (Number) em.createNativeQuery(
                "SELECT COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직구분명 = N'위촉' AND 사업단 = ?2")
                .setParameter(1, month).setParameter(2, businessUnitCode).getSingleResult();
        result.put("재직구분명=위촉", c2.intValue());

        // 3) 재직여부='재직' AND 사원구분='영업사원'
        Number c3 = (Number) em.createNativeQuery(
                "SELECT COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직' AND 사원구분 = N'영업사원' AND 사업단 = ?2")
                .setParameter(1, month).setParameter(2, businessUnitCode).getSingleResult();
        result.put("재직여부=재직+사원구분=영업사원", c3.intValue());

        // 4) 재직구분명 IN ('위촉','재직')
        Number c4 = (Number) em.createNativeQuery(
                "SELECT COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직구분명 IN (N'위촉', N'재직') AND 사업단 = ?2")
                .setParameter(1, month).setParameter(2, businessUnitCode).getSingleResult();
        result.put("재직구분명=위촉or재직", c4.intValue());

        // 5) 재직여부=재직 분포
        List<Object[]> dist = em.createNativeQuery(
                "SELECT 재직구분명, 사원구분, COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직' AND 사업단 = ?2 GROUP BY 재직구분명, 사원구분 ORDER BY COUNT(*) DESC")
                .setParameter(1, month).setParameter(2, businessUnitCode).getResultList();
        List<String> distList = new ArrayList<>();
        for (Object[] r : dist) {
            distList.add(str(r[0]) + "/" + str(r[1]) + "=" + ((Number)r[2]).intValue());
        }
        result.put("재직여부=재직_분포", distList);

        // 6) 전체 회사
        Number total1 = (Number) em.createNativeQuery(
                "SELECT COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직'")
                .setParameter(1, month).getSingleResult();
        result.put("전체_재직여부=재직", total1.intValue());

        Number total2 = (Number) em.createNativeQuery(
                "SELECT COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직구분명 = N'위촉'")
                .setParameter(1, month).getSingleResult();
        result.put("전체_재직구분명=위촉", total2.intValue());

        // 7) 테이블 컬럼 목록
        List<?> cols = em.createNativeQuery(
                "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = N'SY_마감_사원마스터' ORDER BY ORDINAL_POSITION")
                .getResultList();
        List<String> colNames = new ArrayList<>();
        for (Object r : cols) {
            colNames.add(String.valueOf(r).trim());
        }
        result.put("컬럼목록", colNames);

        // 8) 조직권한코드별 분포 (사업단 내)
        List<Object[]> orgAuth = em.createNativeQuery(
                "SELECT 조직권한코드, COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직' AND 사업단 = ?2 GROUP BY 조직권한코드 ORDER BY COUNT(*) DESC")
                .setParameter(1, month).setParameter(2, businessUnitCode).getResultList();
        List<String> orgAuthList = new ArrayList<>();
        for (Object[] r : orgAuth) {
            orgAuthList.add(str(r[0]) + "=" + ((Number)r[1]).intValue());
        }
        result.put("조직권한코드_분포", orgAuthList);

        return result;
    }

    /**
     * 사원의 사업단 필드 기반 로드
     */
    @SuppressWarnings("unchecked")
    private Map<String, List<EmployeeRow>> loadClosingEmployeesByBusinessUnit(String month, String businessUnitCode) {
        List<Object[]> rows = em.createNativeQuery(
                "SELECT 직상점포코드, 사원구분, 직급코드 " +
                "FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직' AND 사업단 = ?2")
                .setParameter(1, month)
                .setParameter(2, businessUnitCode)
                .getResultList();

        List<EmployeeRow> allEmps = new ArrayList<>();
        for (Object[] r : rows) {
            EmployeeRow e = new EmployeeRow();
            e.directStoreCode = str(r[0]);
            e.employeeType = str(r[1]);
            e.positionGradeCode = str(r[2]);
            allEmps.add(e);
        }
        return allEmps.stream().collect(Collectors.groupingBy(e -> e.directStoreCode));
    }

    @SuppressWarnings("unchecked")
    private Map<String, List<EmployeeRow>> loadClosingEmployees(String month, Set<String> storeCodes) {
        List<String> storeList = new ArrayList<>(storeCodes);
        List<EmployeeRow> allEmps = new ArrayList<>();

        for (int i = 0; i < storeList.size(); i += 2000) {
            List<String> chunk = storeList.subList(i, Math.min(i + 2000, storeList.size()));
            StringBuilder sb = new StringBuilder();
            for (int j = 0; j < chunk.size(); j++) {
                if (j > 0) sb.append(",");
                sb.append("?").append(j + 2);
            }
            Query q = em.createNativeQuery(
                    "SELECT 직상점포코드, 사원구분, 직급코드 " +
                    "FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직' AND 직상점포코드 IN (" + sb + ")");
            q.setParameter(1, month);
            for (int j = 0; j < chunk.size(); j++) {
                q.setParameter(j + 2, chunk.get(j));
            }
            List<Object[]> rows = q.getResultList();
            for (Object[] r : rows) {
                EmployeeRow e = new EmployeeRow();
                e.directStoreCode = str(r[0]);
                e.employeeType = str(r[1]);
                e.positionGradeCode = str(r[2]);
                allEmps.add(e);
            }
        }

        return allEmps.stream().collect(Collectors.groupingBy(e -> e.directStoreCode));
    }

    @SuppressWarnings("unchecked")
    private int countTotalEmployees(String month) {
        Object row = em.createNativeQuery(
                "SELECT COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직'")
                .setParameter(1, month)
                .getSingleResult();
        return ((Number) row).intValue();
    }

    @SuppressWarnings("unchecked")
    private int[] classifyTotalEmployees(String month) {
        int[] result = new int[5];
        List<Object[]> rows = em.createNativeQuery(
                "SELECT 사원구분, 직급코드 FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직'")
                .setParameter(1, month)
                .getResultList();
        for (Object[] r : rows) {
            String empType = str(r[0]);
            String pgc = str(r[1]);
            switch (pgc) {
                case "B00": result[0]++; break;
                case "C00": result[1]++; break;
                case "D00": result[2]++; break;
                default:
                    if ("임직원".equals(empType)) result[4]++;
                    else result[3]++;
                    break;
            }
        }
        return result;
    }

    private StoreNode toStoreNode(Object[] r) {
        StoreNode n = new StoreNode();
        n.storeCode = str(r[0]);
        n.directStoreCode = str(r[1]);
        n.storeName = str(r[2]);
        n.useYn = str(r[3]);
        n.businessUnitName = str(r[4]);
        n.businessUnitCode = str(r[5]);
        n.headquartersName = str(r[6]);
        n.headquartersCode = str(r[7]);
        n.subBranchName = str(r[8]);
        n.subBranchCode = str(r[9]);
        n.centerName = str(r[10]);
        n.centerCode = str(r[11]);
        n.teamName = str(r[12]);
        n.teamCode = str(r[13]);
        return n;
    }

    private boolean isActiveStore(String useYn) {
        return "T".equalsIgnoreCase(useYn) || "Y".equalsIgnoreCase(useYn);
    }

    private String calcPrevMonth(String yyyyMM) {
        int year = Integer.parseInt(yyyyMM.substring(0, 4));
        int month = Integer.parseInt(yyyyMM.substring(4, 6));
        month--;
        if (month < 1) {
            month = 12;
            year--;
        }
        return String.format("%04d%02d", year, month);
    }

    private String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }

    private static class StoreNode {
        String storeCode;
        String directStoreCode;
        String storeName;
        String useYn;
        String businessUnitName;
        String businessUnitCode;
        String headquartersName;
        String headquartersCode;
        String subBranchName;
        String subBranchCode;
        String centerName;
        String centerCode;
        String teamName;
        String teamCode;
    }

    private static class EmployeeRow {
        String directStoreCode;
        String employeeType;
        String positionGradeCode;
    }
}
