package com.appdoggaebi.megaliferootback.hr.service;

import jakarta.persistence.EntityManager;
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
     * - 사원마스터의 조직 필드(본부/지점/센터) 기반 계층 구성
     * - 당월 사원수 + 직급별(사업단장/본부장/지점장/FC/내근) 분류
     */
    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> getBranchEnrollment(String baseMonth, String storeCode) {
        String prevMonth = calcPrevMonth(baseMonth);
        String prevPrevMonth = calcPrevMonth(prevMonth);

        // 1) 당월 사원 조회 — 사원의 조직 필드 포함
        List<EmpOrgRow> emps = loadEmployeesWithOrg(baseMonth, storeCode);

        // 2) 전체 행 데이터
        int totalPrevMonth = countTotalEmployees(prevMonth);
        int totalPrevPrevMonth = countTotalEmployees(prevPrevMonth);
        int companyDangwol = countTotalEmployees(baseMonth);
        int[] companyRanks = classifyTotalEmployees(baseMonth);

        List<Map<String, Object>> result = new ArrayList<>();

        // 전체 행 (ROW_LEVEL 0)
        result.add(buildRow("전체", "", "", "", "", "", "", "", "", "",
                companyDangwol, totalPrevMonth, totalPrevPrevMonth, companyRanks, 0, "0000000000"));

        // 사업단명 추출
        String sdName = emps.stream()
                .filter(e -> !e.businessUnitName.isEmpty())
                .map(e -> e.businessUnitName)
                .findFirst().orElse(storeCode);

        // 사업단 행 (ROW_LEVEL 1)
        int[] sdRanks = classifyEmpList(emps);
        result.add(buildRow(sdName, storeCode, "", "", "", "", "", "", "", "",
                emps.size(), 0, 0, sdRanks, 1, storeCode));

        // 3) 본부별 그룹핑 (ROW_LEVEL 2) — 사원의 본부 필드 기준
        Map<String, List<EmpOrgRow>> byHQ = emps.stream()
                .filter(e -> !e.headquartersCode.isEmpty())
                .collect(Collectors.groupingBy(e -> e.headquartersCode, LinkedHashMap::new, Collectors.toList()));

        for (Map.Entry<String, List<EmpOrgRow>> hqEntry : byHQ.entrySet()) {
            String hqCode = hqEntry.getKey();
            List<EmpOrgRow> hqEmps = hqEntry.getValue();
            int[] hqRanks = classifyEmpList(hqEmps);
            String hqName = hqEmps.stream().filter(e -> !e.headquartersName.isEmpty())
                    .map(e -> e.headquartersName).findFirst().orElse("");

            result.add(buildRow(sdName, storeCode, hqName, hqCode, "", "", "", "", "", "",
                    hqEmps.size(), 0, 0, hqRanks, 2, hqCode));

            // 지점별 (ROW_LEVEL 3)
            Map<String, List<EmpOrgRow>> byBranch = hqEmps.stream()
                    .filter(e -> !e.subBranchCode.isEmpty())
                    .collect(Collectors.groupingBy(e -> e.subBranchCode, LinkedHashMap::new, Collectors.toList()));

            for (Map.Entry<String, List<EmpOrgRow>> brEntry : byBranch.entrySet()) {
                String brCode = brEntry.getKey();
                List<EmpOrgRow> brEmps = brEntry.getValue();
                int[] brRanks = classifyEmpList(brEmps);
                String brName = brEmps.stream().filter(e -> !e.subBranchName.isEmpty())
                        .map(e -> e.subBranchName).findFirst().orElse("");

                result.add(buildRow(sdName, storeCode, hqName, hqCode, brName, brCode, "", "", "", "",
                        brEmps.size(), 0, 0, brRanks, 3, brCode));

                // 센터별 (ROW_LEVEL 4)
                Map<String, List<EmpOrgRow>> byCenter = brEmps.stream()
                        .filter(e -> !e.centerCode.isEmpty() && !e.centerCode.equals(brCode))
                        .collect(Collectors.groupingBy(e -> e.centerCode, LinkedHashMap::new, Collectors.toList()));

                for (Map.Entry<String, List<EmpOrgRow>> cEntry : byCenter.entrySet()) {
                    String cCode = cEntry.getKey();
                    List<EmpOrgRow> cEmps = cEntry.getValue();
                    int[] cRanks = classifyEmpList(cEmps);
                    String cName = cEmps.stream().filter(e -> !e.centerName.isEmpty())
                            .map(e -> e.centerName).findFirst().orElse("");

                    result.add(buildRow(sdName, storeCode, hqName, hqCode, brName, brCode,
                            cName, cCode, "", "",
                            cEmps.size(), 0, 0, cRanks, 4, cCode));
                }
            }
        }

        return result;
    }

    /**
     * 사원의 조직 필드 포함 로드
     */
    @SuppressWarnings("unchecked")
    private List<EmpOrgRow> loadEmployeesWithOrg(String month, String businessUnitCode) {
        List<Object[]> rows = em.createNativeQuery(
                "SELECT 직급코드, 사업단명, 본부, 본부명, 지점, 지점명, 센터, 센터명 " +
                "FROM SY_마감_사원마스터 " +
                "WHERE 업적년월 = ?1 AND 재직여부 = N'재직' AND 사원구분 = N'영업사원' AND 사업단 = ?2")
                .setParameter(1, month)
                .setParameter(2, businessUnitCode)
                .getResultList();

        List<EmpOrgRow> result = new ArrayList<>();
        for (Object[] r : rows) {
            EmpOrgRow e = new EmpOrgRow();
            e.positionGradeCode = str(r[0]);
            e.businessUnitName = str(r[1]);
            e.headquartersCode = str(r[2]);
            e.headquartersName = str(r[3]);
            e.subBranchCode = str(r[4]);
            e.subBranchName = str(r[5]);
            e.centerCode = str(r[6]);
            e.centerName = str(r[7]);
            result.add(e);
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

    /**
     * 직급별 분류: [사업단장, 본부장, 지점장, FC, 내근]
     * - B00=사업단장, C00=본부장, D00=지점장
     * - A로 시작하는 직급코드 = 내근
     * - 나머지 = FC
     */
    private int[] classifyEmpList(List<EmpOrgRow> emps) {
        int[] result = new int[5];
        for (EmpOrgRow e : emps) {
            String pgc = e.positionGradeCode != null ? e.positionGradeCode : "";
            switch (pgc) {
                case "B00": result[0]++; break;
                case "C00": result[1]++; break;
                case "D00": result[2]++; break;
                default:
                    if (pgc.startsWith("A")) result[4]++;
                    else result[3]++;
                    break;
            }
        }
        return result;
    }

    @SuppressWarnings("unchecked")
    private int countTotalEmployees(String month) {
        Object row = em.createNativeQuery(
                "SELECT COUNT(*) FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직' AND 사원구분 = N'영업사원'")
                .setParameter(1, month)
                .getSingleResult();
        return ((Number) row).intValue();
    }

    @SuppressWarnings("unchecked")
    private int[] classifyTotalEmployees(String month) {
        int[] result = new int[5];
        List<Object[]> rows = em.createNativeQuery(
                "SELECT 사원구분, 직급코드 FROM SY_마감_사원마스터 WHERE 업적년월 = ?1 AND 재직여부 = N'재직' AND 사원구분 = N'영업사원'")
                .setParameter(1, month)
                .getResultList();
        for (Object[] r : rows) {
            String pgc = str(r[1]);
            switch (pgc) {
                case "B00": result[0]++; break;
                case "C00": result[1]++; break;
                case "D00": result[2]++; break;
                default:
                    if (pgc.startsWith("A")) result[4]++;
                    else result[3]++;
                    break;
            }
        }
        return result;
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

    private static class EmpOrgRow {
        String positionGradeCode;
        String businessUnitName;
        String headquartersCode;
        String headquartersName;
        String subBranchCode;
        String subBranchName;
        String centerCode;
        String centerName;
    }
}
