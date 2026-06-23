package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import jakarta.persistence.EntityManager;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 수수료명세서 상세 조회 서비스
 * SP: P_수수료명세서_업적_씨제이라이프 (메가라이프 본부코드=0000000010 전용)
 *
 * 핵심 분류 기준: 상품보종(productSubType) 컬럼
 *   - 상품보종='' → FC insurer table (모집/고객관리 수수료)
 *   - 상품보종='시상(현금)' → 기타수수료
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class AllowanceDetailService {

    private final EntityManager em;
    private final CommissionSummaryEmployeeQdslRepository commissionSummaryRepository;
    private final ClosingDataCacheService closingDataCacheService;

    private static final Set<String> NEW_CONTRACT_NAMES = Set.of(
            "초회수수료", "모집수수료", "선지급수수료"
    );
    private static final Set<String> ETC_COMMISSION_NAMES = Set.of(
            "기타", "성과수수료", "장기근속수수료", "교육수수료"
    );

    public Map<String, Object> getAllowanceDetail(String performanceMonth, String employeeCode, boolean testMode) {
        Map<String, Object> result = new LinkedHashMap<>();

        try {
            long t0 = System.currentTimeMillis();

            // ── 사원 정보 ──
            Map<String, String> insurerNameMap = closingDataCacheService.getInsurerNameMap();
            SyClosingEmployeeMaster emp = closingDataCacheService.getEmployeeMap().get(employeeCode);

            Map<String, String> employeeInfo = new LinkedHashMap<>();
            employeeInfo.put("employeeCode", employeeCode);
            employeeInfo.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            employeeInfo.put("rankName", emp != null ? emp.getPositionGradeName() : "");
            employeeInfo.put("departmentName", buildDepartmentName(emp));
            employeeInfo.put("performanceMonth", performanceMonth);
            result.put("employeeInfo", employeeInfo);

            // ── 1. 수수료상세_사원 — FC rows (상품보종 포함 조회) ──
            String detailTable = testMode ? "TEST_수수료상세_사원" : "수수료상세_사원";
            List<Map<String, Object>> fcDetailRows = queryFcDetail(performanceMonth, employeeCode, detailTable);

            // 상품보종 기준으로 분리: empty → FC insurer, '시상(현금)' → 기타
            List<Map<String, Object>> fcInsurerRows = new ArrayList<>();
            List<Map<String, Object>> bonusRows = new ArrayList<>();
            for (Map<String, Object> r : fcDetailRows) {
                String subType = (String) r.get("productSubType");
                if (subType != null && !subType.isEmpty()) {
                    bonusRows.add(r);
                } else {
                    fcInsurerRows.add(r);
                }
            }

            // (a) 당월업적 — 수수료구분='FC', 상품보종='', 신계약 수수료명만
            result.put("monthlyPerformance", buildMonthlyPerformance(fcInsurerRows));

            // (b) 모집/고객관리 수수료 — 수수료구분='FC', 상품보종=''
            result.put("fcCommission", buildFcCommissionTable(fcInsurerRows, insurerNameMap));
            long fcTotal = fcInsurerRows.stream().mapToLong(r -> toLong(r.get("paymentAmount"))).sum();
            result.put("fcTotal", fcTotal);

            // ── 2. OV — 수수료구분 NOT IN ('FC','예외처리'), 지급구분 IN ('지급','환수'), 상품보종='' ──
            List<Map<String, Object>> ovRows = queryOvDetail(performanceMonth, employeeCode, detailTable);
            result.put("ovCommission", buildOvTable(ovRows));
            long ovTotal = ovRows.stream().mapToLong(r -> toLong(r.get("paymentAmount"))).sum();
            result.put("ovTotal", ovTotal);

            // ── 3. 기타수수료 ──
            List<Map<String, Object>> otherItems = new ArrayList<>();

            // (a) FC 기타 수수료명 (기타, 성과수수료, 장기근속수수료, 교육수수료)
            List<Map<String, Object>> etcFcRows = queryEtcFcDetail(performanceMonth, employeeCode, detailTable);
            for (Map<String, Object> r : etcFcRows) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("item", r.get("commissionName"));
                m.put("count", toInt(r.get("count")));
                m.put("amount", toLong(r.get("paymentAmount")));
                otherItems.add(m);
            }

            // (b) 시상(현금) — 상품보종='시상(현금)' 전체
            List<Map<String, Object>> bonusCashRows = queryBonusCash(performanceMonth, employeeCode, detailTable);
            otherItems.addAll(bonusCashRows);

            result.put("otherCommission", otherItems);
            long otherTotal = otherItems.stream().mapToLong(r -> toLong(r.get("amount"))).sum();
            result.put("otherTotal", otherTotal);

            // 수수료 총계
            long commissionTotal = fcTotal + ovTotal + otherTotal;
            result.put("commissionTotal", commissionTotal);

            // ── 4. 수수료집계_사원 — 최종지급액산출 ──
            long preTaxPayment = 0, incomeTax = 0, residentTax = 0;
            long actualPayment = 0;
            long prevMonthUnrecovered = 0, currentMonthRefund = 0, currentMonthUnrecoveredBal = 0;
            long preTaxOtherPayment = 0, preTaxOtherGoods = 0;
            long afterTaxPayment = 0, afterTaxOtherCredit = 0;
            long preTaxOtherDeduction = 0;

            if (testMode) {
                // TEST 모드: TEST_수수료집계_사원에서 native SQL 조회
                List<Map<String, Object>> summRows = querySummaryAsMap("TEST_수수료집계_사원", performanceMonth, employeeCode);
                for (Map<String, Object> sm : summRows) {
                    preTaxPayment += nvlObj(sm.get("세전지급액"));
                    incomeTax += nvlObj(sm.get("소득세"));
                    residentTax += nvlObj(sm.get("주민세"));
                    actualPayment += nvlObj(sm.get("실지급액"));
                    prevMonthUnrecovered += nvlObj(sm.get("전월미환수잔액"));
                    currentMonthRefund += nvlObj(sm.get("당월환수금액"));
                    currentMonthUnrecoveredBal += nvlObj(sm.get("당월미환수잔액"));
                    preTaxOtherPayment += nvlObj(sm.get("기타지급세전"));
                    preTaxOtherGoods += nvlObj(sm.get("기타지급세전물품"));
                    afterTaxPayment += nvlObj(sm.get("세후지급액"));
                    afterTaxOtherCredit += nvlObj(sm.get("기타지급세후")) + nvlObj(sm.get("기타공제세후"));
                    preTaxOtherDeduction += nvlObj(sm.get("기타공제세전"));
                }
            } else {
                List<CommissionSummaryEmployee> summaryList = commissionSummaryRepository.search(
                        performanceMonth, employeeCode, null, null, null, null, null);
                for (CommissionSummaryEmployee s : summaryList) {
                    preTaxPayment += nvl(s.getPreTaxPayment());
                    incomeTax += nvl(s.getIncomeTax());
                    residentTax += nvl(s.getResidentTax());
                    actualPayment += nvl(s.getActualPayment());
                    prevMonthUnrecovered += nvl(s.getPreviousMonthUnrecoveredBalance());
                    currentMonthRefund += nvl(s.getCurrentMonthRefundAmount());
                    currentMonthUnrecoveredBal += nvl(s.getCurrentMonthUnrecoveredBalance());
                    preTaxOtherPayment += nvl(s.getOtherPaymentPreTax());
                    preTaxOtherGoods += nvl(s.getOtherPaymentPreTaxGoods());
                    afterTaxPayment += nvl(s.getAfterTaxPayment());
                    afterTaxOtherCredit += nvl(s.getOtherPaymentAfterTax()) + nvl(s.getOtherDeductionAfterTax());
                    preTaxOtherDeduction += nvl(s.getOtherDeductionPreTax());
                }
            }

            // ── 최종지급액산출 계산 (SP 수수료결과 section 기반) ──
            Map<String, Object> calc = new LinkedHashMap<>();
            // (1) 수수료총계 = FC + OV + 기타
            calc.put("commissionTotal", commissionTotal);
            // (2) 예외과표 = 기타지급세전
            long exceptionTaxBase = preTaxOtherPayment;
            calc.put("exceptionTaxBase", exceptionTaxBase);
            // (3) 과표합계 = 세전지급액
            long taxBaseTotal = preTaxPayment;
            calc.put("taxBaseTotal", taxBaseTotal);
            // (4) 원천세 = 소득세 + 주민세
            long withholdingTax = incomeTax + residentTax;
            calc.put("withholdingTax", withholdingTax);
            // (5) 원천세기공제 = 기타공제세전
            long withholdingTaxDed = preTaxOtherDeduction;
            calc.put("withholdingTaxDeduction", withholdingTaxDed);
            // (6) 세후지급액
            calc.put("afterTaxPayment", afterTaxPayment);
            // (7) 기지급공제 = 기타지급세전물품
            long prevPaymentDed = preTaxOtherGoods;
            calc.put("previousPaymentDeduction", prevPaymentDed);
            // (8) 최종세후지급액 = 세후지급액 - 기지급공제
            long finalAfterTax = afterTaxPayment - prevPaymentDed;
            calc.put("finalAfterTaxPayment", finalAfterTax);
            // (9) 세후지급공제 = 기타지급세후 + 기타공제세후
            calc.put("afterTaxDeductionAmount", afterTaxOtherCredit);
            // 미환수
            calc.put("prevMonthUnrecovered", prevMonthUnrecovered);
            calc.put("currentMonthRefund", currentMonthRefund);
            calc.put("unrecoveredBalance", currentMonthUnrecoveredBal);
            // 적립금
            long[] accumulation = queryAccumulation(performanceMonth, employeeCode);
            calc.put("prevAccumulation", accumulation[0]);
            calc.put("currentAccumulation", accumulation[1]);
            calc.put("accumulationTotal", accumulation[2]);
            // 실지급액
            calc.put("actualPayment", actualPayment);
            result.put("finalCalc", calc);

            result.put("result", true);
            result.put("message", "조회 성공");
            log.info("[allowance-detail] {}ms, emp={}", System.currentTimeMillis() - t0, employeeCode);
        } catch (Exception e) {
            log.error("수수료명세서 상세 조회 실패: month={}, emp={}", performanceMonth, employeeCode, e);
            result.put("result", false);
            result.put("message", e.getMessage());
        }

        return result;
    }

    // ── FC 상세 조회 (상품보종 포함) — SP 유지계약 section ──

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> queryFcDetail(String month, String empCode, String table) {
        String sql = "SELECT 제휴사, 수수료명, 상품종류, ISNULL(상품보종,'') AS 상품보종, " +
                "COUNT(*) AS cnt, SUM(ISNULL(지급액,0)) AS total_amount, " +
                "SUM(ISNULL(납입보험료,0)) AS total_premium, SUM(ISNULL(환산보험료,0)) AS total_converted " +
                "FROM " + table + " WITH (NOLOCK) " +
                "WHERE 업적년월 = :m AND 사원코드 = :e " +
                "AND 수수료구분 = 'FC' " +
                "AND (수수료명 LIKE '초회%' OR 수수료명 LIKE '유지%' OR 수수료명 LIKE '환수%' " +
                "     OR 수수료명 LIKE '모집수수료%' OR 수수료명 LIKE '계약관리수수료%') " +
                "AND 지급액 <> 0 " +
                "GROUP BY 제휴사, 수수료명, 상품종류, ISNULL(상품보종,'')";
        return mapFcRows(em.createNativeQuery(sql)
                .setParameter("m", month).setParameter("e", empCode)
                .getResultList());
    }

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> mapFcRows(List<Object[]> rows) {
        List<Map<String, Object>> result = new ArrayList<>(rows.size());
        for (Object[] r : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("partnerCompany", str(r[0]));
            m.put("commissionName", str(r[1]));
            m.put("productCategory", str(r[2]));
            m.put("productSubType", str(r[3]));
            m.put("count", ((Number) r[4]).intValue());
            m.put("paymentAmount", ((Number) r[5]).longValue());
            m.put("premium", r[6] != null ? ((Number) r[6]).longValue() : 0L);
            m.put("convertedPremium", r[7] != null ? ((Number) r[7]).longValue() : 0L);
            result.add(m);
        }
        return result;
    }

    // ── OV 조회 — SP OV section (본부코드=0000000010) ──

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> queryOvDetail(String month, String empCode, String table) {
        String sql = "SELECT 수수료명, COUNT(*) AS cnt, SUM(ISNULL(지급액,0)) AS total " +
                "FROM " + table + " WITH (NOLOCK) " +
                "WHERE 업적년월 = :m AND 사원코드 = :e " +
                "AND 수수료구분 NOT IN ('FC','예외처리') " +
                "AND 지급구분 IN ('지급','환수') " +
                "AND ISNULL(상품보종,'') = '' " +
                "GROUP BY 수수료명";
        List<Object[]> rows = em.createNativeQuery(sql)
                .setParameter("m", month).setParameter("e", empCode)
                .getResultList();
        List<Map<String, Object>> result = new ArrayList<>();
        for (Object[] r : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("commissionName", str(r[0]));
            m.put("count", ((Number) r[1]).intValue());
            m.put("paymentAmount", ((Number) r[2]).longValue());
            result.add(m);
        }
        return result;
    }

    // ── 기타 FC 수수료명 (기타,성과수수료,장기근속수수료,교육수수료) — SP 기타 section part 1 ──

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> queryEtcFcDetail(String month, String empCode, String table) {
        String sql = "SELECT 수수료명, COUNT(*) AS cnt, SUM(ISNULL(지급액,0)) AS total " +
                "FROM " + table + " WITH (NOLOCK) " +
                "WHERE 업적년월 = :m AND 사원코드 = :e " +
                "AND 수수료구분 IN ('FC') " +
                "AND 지급구분 IN ('지급','환수') " +
                "AND 수수료명 IN ('기타','성과수수료','장기근속수수료','교육수수료') " +
                "GROUP BY 수수료명";
        List<Object[]> rows = em.createNativeQuery(sql)
                .setParameter("m", month).setParameter("e", empCode)
                .getResultList();
        List<Map<String, Object>> result = new ArrayList<>();
        for (Object[] r : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("commissionName", str(r[0]));
            m.put("count", ((Number) r[1]).intValue());
            m.put("paymentAmount", ((Number) r[2]).longValue());
            result.add(m);
        }
        return result;
    }

    // ── 시상(현금) — SP 기타 section 본부코드=0000000010 전용 ──

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> queryBonusCash(String month, String empCode, String table) {
        String sql = "SELECT 상품보종, COUNT(*) AS cnt, SUM(ISNULL(지급액,0)) AS total " +
                "FROM " + table + " WITH (NOLOCK) " +
                "WHERE 업적년월 = :m AND 사원코드 = :e " +
                "AND 지급구분 IN ('지급','환수') " +
                "AND ISNULL(상품보종,'') = '시상(현금)' " +
                "GROUP BY 상품보종";
        List<Object[]> rows = em.createNativeQuery(sql)
                .setParameter("m", month).setParameter("e", empCode)
                .getResultList();
        List<Map<String, Object>> result = new ArrayList<>();
        for (Object[] r : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("item", str(r[0]));
            m.put("count", ((Number) r[1]).intValue());
            m.put("amount", ((Number) r[2]).longValue());
            result.add(m);
        }
        return result;
    }

    // ── 적립금 조회 — SP 수수료결과 section (메가라이프 전용: 적립일자=마감일자) ──

    private long[] queryAccumulation(String performanceMonth, String employeeCode) {
        // 메가라이프는 적립일자=마감일자(월말) 기준
        String closingDate = calcClosingDate(performanceMonth);

        long prevBalance = 0, currentDeposit = 0, accTotal = 0;
        try {
            // 당월적립 (적립일자 = 마감일자)
            String sql1 = "SELECT ISNULL(SUM(금액), 0) FROM 수수료적립 WITH (NOLOCK) " +
                    "WHERE 사원코드 = :e AND 적립일자 = :d";
            Number n1 = (Number) em.createNativeQuery(sql1)
                    .setParameter("e", employeeCode).setParameter("d", closingDate)
                    .getSingleResult();
            currentDeposit = n1 != null ? n1.longValue() : 0;

            // 적립누계 (적립일자 <= 마감일자)
            String sql2 = "SELECT ISNULL(SUM(금액), 0) FROM 수수료적립 WITH (NOLOCK) " +
                    "WHERE 사원코드 = :e AND 적립일자 <= :d";
            Number n2 = (Number) em.createNativeQuery(sql2)
                    .setParameter("e", employeeCode).setParameter("d", closingDate)
                    .getSingleResult();
            accTotal = n2 != null ? n2.longValue() : 0;

            // 전월잔액 (적립일자 < 마감일자)
            String sql3 = "SELECT ISNULL(SUM(금액), 0) FROM 수수료적립 WITH (NOLOCK) " +
                    "WHERE 사원코드 = :e AND 적립일자 < :d";
            Number n3 = (Number) em.createNativeQuery(sql3)
                    .setParameter("e", employeeCode).setParameter("d", closingDate)
                    .getSingleResult();
            prevBalance = n3 != null ? n3.longValue() : 0;
        } catch (Exception e) {
            log.warn("적립금 조회 실패: {}", e.getMessage());
        }
        return new long[]{prevBalance, currentDeposit, accTotal};
    }

    /** YYYYMM → 해당 월 마지막 날짜 (YYYYMMDD) */
    private String calcClosingDate(String performanceMonth) {
        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));
        // 다음달 1일에서 하루 빼기
        java.time.LocalDate lastDay = java.time.LocalDate.of(year, month, 1).plusMonths(1).minusDays(1);
        return String.format("%04d%02d%02d", lastDay.getYear(), lastDay.getMonthValue(), lastDay.getDayOfMonth());
    }

    // ── 당월업적 빌더 (FC 신계약 기준, 상품보종='' 만) ──

    private Map<String, Object> buildMonthlyPerformance(List<Map<String, Object>> fcInsurerRows) {
        List<Map<String, Object>> fcNewRows = fcInsurerRows.stream()
                .filter(r -> {
                    String name = (String) r.get("commissionName");
                    return name != null && NEW_CONTRACT_NAMES.contains(name);
                })
                .toList();

        Map<String, Object> perf = new LinkedHashMap<>();
        String[] categories = {"장기", "일반", "자동차"};
        for (String cat : categories) {
            List<Map<String, Object>> catRows = fcNewRows.stream()
                    .filter(r -> cat.equals(r.get("productCategory")))
                    .toList();
            int count = catRows.stream().mapToInt(r -> toInt(r.get("count"))).sum();
            long premium = catRows.stream().mapToLong(r -> toLong(r.get("premium"))).sum();
            long converted = catRows.stream().mapToLong(r -> toLong(r.get("convertedPremium"))).sum();
            perf.put(cat + "_count", count);
            perf.put(cat + "_premium", premium);
            if ("장기".equals(cat)) {
                perf.put(cat + "_converted", converted);
            }
        }

        // 환수 row 추가
        List<Map<String, Object>> refundRows = fcInsurerRows.stream()
                .filter(r -> "환수수수료".equals(r.get("commissionName")))
                .toList();
        if (!refundRows.isEmpty()) {
            for (String cat : categories) {
                List<Map<String, Object>> catRows = refundRows.stream()
                        .filter(r -> cat.equals(r.get("productCategory")))
                        .toList();
                int count = catRows.stream().mapToInt(r -> toInt(r.get("count"))).sum();
                long premium = catRows.stream().mapToLong(r -> toLong(r.get("premium"))).sum();
                long converted = catRows.stream().mapToLong(r -> toLong(r.get("convertedPremium"))).sum();
                perf.put("refund_" + cat + "_count", count);
                perf.put("refund_" + cat + "_premium", premium);
                if ("장기".equals(cat)) {
                    perf.put("refund_" + cat + "_converted", converted);
                }
            }
        }

        return perf;
    }

    // ── 모집/고객관리 수수료 테이블 (보험사별 × 신계약/유지계약/일반/자동차) ──

    private List<Map<String, Object>> buildFcCommissionTable(
            List<Map<String, Object>> fcRows, Map<String, String> insurerNameMap) {

        Map<String, List<Map<String, Object>>> byInsurer = fcRows.stream()
                .filter(r -> r.get("partnerCompany") != null)
                .collect(Collectors.groupingBy(r -> (String) r.get("partnerCompany"),
                        LinkedHashMap::new, Collectors.toList()));

        List<Map<String, Object>> table = new ArrayList<>();
        for (Map.Entry<String, List<Map<String, Object>>> entry : byInsurer.entrySet()) {
            String code = entry.getKey();
            List<Map<String, Object>> rows = entry.getValue();

            Map<String, Object> row = new LinkedHashMap<>();
            row.put("insurerCode", code);
            row.put("insurerName", insurerNameMap.getOrDefault(code, code));

            // 장기 신계약 (초회%,모집수수료%)
            var ltNew = filterBy(rows, "장기", true);
            row.put("ltNewCount", sumCount(ltNew));
            row.put("ltNewAmount", sumAmount(ltNew));

            // 장기 유지계약 (유지%,환수%,계약관리수수료%)
            var ltMaint = filterBy(rows, "장기", false);
            row.put("ltMaintCount", sumCount(ltMaint));
            row.put("ltMaintAmount", sumAmount(ltMaint));

            // 일반
            var general = filterByCat(rows, "일반");
            row.put("generalCount", sumCount(general));
            row.put("generalAmount", sumAmount(general));

            // 자동차
            var auto = filterByCat(rows, "자동차");
            row.put("autoCount", sumCount(auto));
            row.put("autoAmount", sumAmount(auto));

            long total = rows.stream().mapToLong(r -> toLong(r.get("paymentAmount"))).sum();
            row.put("total", total);

            if (total != 0) {
                table.add(row);
            }
        }

        table.sort(Comparator.comparing(r -> (String) r.get("insurerCode")));
        return table;
    }

    // ── OV 테이블 ──

    private List<Map<String, Object>> buildOvTable(List<Map<String, Object>> ovRows) {
        List<Map<String, Object>> result = new ArrayList<>();
        for (Map<String, Object> r : ovRows) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("item", r.get("commissionName"));
            m.put("count", toInt(r.get("count")));
            m.put("amount", toLong(r.get("paymentAmount")));
            result.add(m);
        }
        return result;
    }

    // ── 헬퍼 ──

    private List<Map<String, Object>> filterBy(List<Map<String, Object>> rows, String category, boolean isNew) {
        return rows.stream()
                .filter(r -> category.equals(r.get("productCategory")))
                .filter(r -> {
                    String name = (String) r.get("commissionName");
                    return isNew == (name != null && NEW_CONTRACT_NAMES.contains(name));
                })
                .toList();
    }

    private List<Map<String, Object>> filterByCat(List<Map<String, Object>> rows, String category) {
        return rows.stream()
                .filter(r -> category.equals(r.get("productCategory")))
                .toList();
    }

    private int sumCount(List<Map<String, Object>> rows) {
        return rows.stream().mapToInt(r -> toInt(r.get("count"))).sum();
    }

    private long sumAmount(List<Map<String, Object>> rows) {
        return rows.stream().mapToLong(r -> toLong(r.get("paymentAmount"))).sum();
    }

    /**
     * 수수료집계_사원 or TEST_수수료집계_사원을 Map 형태로 조회 (testMode 지원).
     */
    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> querySummaryAsMap(String table, String month, String empCode) {
        String sql = "SELECT 세전지급액, 소득세, 주민세, 실지급액, " +
                "전월미환수잔액, 당월환수금액, 당월미환수잔액, " +
                "기타지급세전, 기타지급세전물품, 세후지급액, " +
                "기타지급세후, 기타공제세후, 기타공제세전 " +
                "FROM " + table + " WITH (NOLOCK) " +
                "WHERE 업적년월 = :m AND 사원코드 = :e";
        List<Object[]> rows = em.createNativeQuery(sql)
                .setParameter("m", month).setParameter("e", empCode)
                .getResultList();
        List<Map<String, Object>> result = new ArrayList<>();
        String[] cols = {"세전지급액","소득세","주민세","실지급액",
                "전월미환수잔액","당월환수금액","당월미환수잔액",
                "기타지급세전","기타지급세전물품","세후지급액",
                "기타지급세후","기타공제세후","기타공제세전"};
        for (Object[] r : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            for (int i = 0; i < cols.length && i < r.length; i++) {
                m.put(cols[i], r[i]);
            }
            result.add(m);
        }
        return result;
    }

    private static long nvlObj(Object v) {
        if (v == null) return 0L;
        return v instanceof Number ? ((Number) v).longValue() : 0L;
    }

    private static long nvl(Long v) { return v != null ? v : 0L; }

    private static long toLong(Object v) {
        if (v == null) return 0L;
        return v instanceof Number ? ((Number) v).longValue() : 0L;
    }

    private static int toInt(Object v) {
        if (v == null) return 0;
        return v instanceof Number ? ((Number) v).intValue() : 0;
    }

    private static String str(Object v) {
        return v != null ? v.toString().trim() : "";
    }

    /** SP 사원조직 문자열 재현: 사업단명 / 본부명 / 지점명 / 센터명 or 팀명 */
    private String buildDepartmentName(SyClosingEmployeeMaster emp) {
        if (emp == null) return "";
        StringBuilder sb = new StringBuilder();
        appendIfPresent(sb, emp.getBusinessUnitName());
        appendIfPresent(sb, emp.getHeadquartersName());
        appendIfPresent(sb, emp.getSubBranchName());
        // 팀명 우선, 없으면 센터명
        String team = emp.getTeamName();
        String center = emp.getName(); // 센터명
        if (team != null && !team.trim().isEmpty()) {
            appendIfPresent(sb, team);
        } else if (center != null && !center.trim().isEmpty()) {
            appendIfPresent(sb, center);
        }
        return sb.toString();
    }

    private void appendIfPresent(StringBuilder sb, String val) {
        if (val != null && !val.trim().isEmpty()) {
            if (sb.length() > 0) sb.append(" / ");
            sb.append(val.trim());
        }
    }
}
