package com.appdoggaebi.megaliferootback.stats.controller;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.NewContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.repository.NewContractMasterQdslRepository;
import com.appdoggaebi.megaliferootback.stats.service.StatsService;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/stats")
@Slf4j
public class StatsController {

    private final StatsService statsService;
    private final ClosingDataCacheService closingDataCacheService;
    private final NewContractMasterQdslRepository newContractMasterRepository;


    /**
     * 영업일보(인별,조직) - ContractService 위임, 집계는 프론트에서 처리
     * bonsa(본사DATA) → managementMode='1'(수금사원), saeobdan(사업단DATA) → managementMode='2'(모집사원)
     */
    @GetMapping("/daily-report/contracts")
    public List<Dto0_ContractMaster> getDailyReportContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String dataSource) {

        // insurerType → insurerCode prefix 변환 (생보=ISR1, 손보=ISR2)
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        boolean isSaeobdan = "saeobdan".equals(dataSource);

        // ── SP 로직: 사업단 → 계약마스터_GA, 본사 → 계약마스터 ──
        if (isSaeobdan) {
            // 사업단 모드: 계약마스터_GA 원본 테이블 조회 (GA_2V 뷰 대신 — 5개 JOIN 제거로 성능 개선)
            return statsService.searchGaContracts(
                    resolvedInsurerCode, contractDateFrom, contractDateTo,
                    employeeCode, contractType, paymentMethod, storeCode);
        } else {
            // ── 본사 모드: 기존 계약마스터 조회 (SP L146-178) ──
            String managementMode = "1"; // 수금사원
            String collectionEmpCode = employeeCode;

            ResponseContractMasterPage resp = statsService.searchContractsResponse(
                    resolvedInsurerCode,    // insuranceCompanyCode
                    null,                   // policyNumber
                    contractDateFrom,       // contractDateFrom
                    contractDateTo,         // contractDateTo
                    "C01",                  // contractStatus — TODO: SP는 전체이지만 루트가 더 많으므로 유지
                    null,                   // contractorName
                    null,                   // insuredName
                    null,                   // recruitEmployeeCode
                    collectionEmpCode,      // collectionEmployeeCode
                    contractType,           // contractType (장기/일반)
                    null,                   // insuranceTypeCode
                    null,                   // productGroup
                    storeCode,              // storeCode
                    null,                   // collectionStatus
                    null,                   // contractTransferType
                    paymentMethod,          // paymentMethod
                    null,                   // lastPaymentMonthFrom
                    null,                   // lastPaymentMonthTo
                    managementMode,         // managementMode
                    null,                   // employeeStatus
                    false);                 // includeClosedDismissed

            return resp.getContent() != null ? resp.getContent() : Collections.emptyList();
        }
    }


    /**
     * 보험사별 현황 - ContractService 위임, 집계는 프론트에서 처리
     * bonsa(본사DATA) → managementMode='1'(수금사원), saeobdan(사업단DATA) → managementMode='2'(모집사원)
     */
    @GetMapping("/insurance-status/contracts")
    public List<Dto0_ContractMaster> getInsuranceStatusContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String dataSource) {

        // ── SP: P_MonthlyAchievementStatus_보험사월별매출 ──
        // SP는 신계약마스터v + 접수상태='정산' + 조직필터 없음 (전사 데이터)
        // SP 파라미터: @업적년도 (년도만) — 조직/사원/계약상태 필터 없음
        log.info("getInsuranceStatusContracts - dateFrom={}, dateTo={}, insurerCode={}, insurerType={}, productType={}, storeCode={}",
                contractDateFrom, contractDateTo, insurerCode, insurerType, productType, storeCode);

        // insurerType → insurerCode prefix 변환
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        // 날짜 하이픈 제거 (프론트: 2026-03-01 → DB: 20260301)
        String dateFrom = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
        String dateTo = contractDateTo != null ? contractDateTo.replace("-", "") : null;

        // 조직필터 적용 (프론트 조직 선택 기준으로 필터링)
        Set<String> orgStoreCodes = statsService.getOrgStoreCodes(storeCode);
        String latestMonth = closingDataCacheService.getLatestMonth();

        // 신계약마스터 조회 (접수상태='정산' + 조직필터)
        List<NewContractMaster> results = newContractMasterRepository.search(
                "정산",                  // receptionStatus
                dateFrom,               // contractDateFrom (하이픈 제거)
                dateTo,                 // contractDateTo (하이픈 제거)
                resolvedInsurerCode,    // insuranceCompanyCode
                null,                   // insuranceTypeCode
                null,                   // contractType — 신계약마스터는 계약구분이 전부 NULL
                null,                   // policyNumber
                null,                   // contractorName
                null,                   // insuredName
                orgStoreCodes,          // orgStoreCodes — 조직필터 적용
                latestMonth);           // latestMonth

        // NewContractMaster → Dto0_ContractMaster 변환 + 조직 enrichment
        List<Dto0_ContractMaster> dtoList = results.stream()
                .map(Dto0_ContractMaster::new)
                .collect(Collectors.toList());

        // 신계약마스터는 수금사원코드가 없음 → 모집사원코드를 수금사원코드에 복사 (프론트 호환)
        for (Dto0_ContractMaster dto : dtoList) {
            if ((dto.getCollectionEmployeeCode() == null || dto.getCollectionEmployeeCode().isBlank())
                    && dto.getRecruitEmployeeCode() != null) {
                dto.setCollectionEmployeeCode(dto.getRecruitEmployeeCode());
                dto.setCollectionEmployeeName(dto.getRecruitEmployeeName());
            }
        }
        // 모집사원코드 기준으로 조직 정보 enrichment
        statsService.enrichDtoList(dtoList, dateFrom, true);
        return dtoList;
    }


    /**
     * 부서별 업적순위 - ContractService 위임, 집계는 프론트에서 처리
     * 프론트에서 queryType/rankingType에 따라 그룹핑+정렬 처리
     */
    @GetMapping("/dept-ranking/contracts")
    public List<Dto0_ContractMaster> getDeptRankingContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String dataSource) {

        String managementMode = "1";

        // insurerType → insurerCode prefix 변환 (생보=ISR1, 손보=ISR2)
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }


        ResponseContractMasterPage resp = statsService.searchContractsResponse(
                resolvedInsurerCode,    // insuranceCompanyCode
                null,                   // policyNumber
                contractDateFrom,       // contractDateFrom
                contractDateTo,         // contractDateTo
                contractStatus,         // contractStatus
                null,                   // contractorName
                null,                   // insuredName
                null,                   // recruitEmployeeCode
                null,                   // collectionEmployeeCode
                productType,            // contractType (장기/일반/자동차)
                null,                   // insuranceTypeCode
                null,                   // productGroup
                storeCode,              // storeCode
                null,                   // collectionStatus
                null,                   // contractTransferType
                paymentMethod,          // paymentMethod
                null,                   // lastPaymentMonthFrom
                null,                   // lastPaymentMonthTo
                managementMode,         // managementMode
                null,                   // employeeStatus
                false);                 // includeClosedDismissed

        // MegaNet 부문별업적순위는 사원구분 필터 없음 (영업사원+임직원 모두 포함)
        // searchContractsResponse가 이미 조직필터(storeCode) 처리하므로 추가 필터 불필요
        return resp.getContent() != null ? resp.getContent() : Collections.emptyList();
    }

    /**
     * 보험사별 실적순위 - ContractService 위임, 집계는 프론트에서 처리
     * performanceMonth(YYYYMM) → 전월01~당월말 범위로 계약 조회 (contractStatus=null, 프론트에서 분리)
     */
    /**
     * 보험사별 실적순위 — SP: P_통계_보험사실적순위
     *
     * SP 핵심 로직:
     *   본사(@등록구분=0): 계약마스터_통계V + F_ORG_TopDown + 납입주기 IN (월납,6월납,연납,년납)
     *   사업단(@등록구분=1): 계약마스터_GA_2V + F_ORG_TopDown + 납입방법 IN (월납,6월납,연납,년납)
     *   당월: 계약상태='C01', 전월: 계약상태 NOT IN ('C02','C04','C09','C11')
     *   전월 종료일: 당월이 현재월이면 전월+오늘일자, 과거월이면 전월말일
     */
    @GetMapping("/insurance-ranking/contracts")
    public List<Dto0_ContractMaster> getInsuranceRankingContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String dataSource) {

        if (performanceMonth == null || performanceMonth.length() < 6) return Collections.emptyList();

        int year = Integer.parseInt(performanceMonth.substring(0, 4));
        int month = Integer.parseInt(performanceMonth.substring(4, 6));

        // 전월 계산
        int prevYear = month == 1 ? year - 1 : year;
        int prevMonth = month == 1 ? 12 : month - 1;
        String prevFrom = String.format("%04d%02d01", prevYear, prevMonth);

        // SP 로직: 당월이 현재월이면 전월종료일=전월+오늘일자 (영업일 비교)
        java.time.LocalDate today = java.time.LocalDate.now();
        String todayStr = today.format(java.time.format.DateTimeFormatter.ofPattern("yyyyMMdd"));
        String currentYM = todayStr.substring(0, 6);

        String prevTo;
        String currentFrom = performanceMonth + "01";
        String currentTo;

        if (performanceMonth.equals(currentYM)) {
            // 당월 = 현재월 → 전월종료일 = 전월 + 오늘 일자
            prevTo = String.format("%04d%02d", prevYear, prevMonth) + todayStr.substring(6, 8);
            currentTo = todayStr;
        } else {
            // 과거월 → 전월말일, 당월말일
            java.time.YearMonth prevYm = java.time.YearMonth.of(prevYear, prevMonth);
            prevTo = String.format("%04d%02d%02d", prevYear, prevMonth, prevYm.lengthOfMonth());
            java.time.YearMonth curYm = java.time.YearMonth.of(year, month);
            currentTo = performanceMonth + String.format("%02d", curYm.lengthOfMonth());
        }

        boolean isSaeobdan = "saeobdan".equals(dataSource);

        // SP: 납입주기 IN ('월납','6월납','연납','년납') — 일시납 제외
        Set<String> allowedCycles = Set.of("월납", "6월납", "연납", "년납");

        if (isSaeobdan) {
            // ── 사업단 모드: 계약마스터_GA (SP @등록구분=1) ──
            List<Dto0_ContractMaster> gaResults = statsService.searchGaContracts(
                    null, prevFrom, currentTo,
                    null, null, null, storeCode);
            return gaResults.stream()
                    .filter(c -> c.getPaymentCycle() != null && allowedCycles.contains(c.getPaymentCycle()))
                    .collect(Collectors.toList());
        }

        // ── 본사 모드: 계약마스터 (SP @등록구분=0) ──
        String managementMode = "1";

        ResponseContractMasterPage resp = statsService.searchContractsResponse(
                null, null, prevFrom, currentTo,
                null, null, null, null, null,
                null, null, null, storeCode,
                null, null, null, null, null,
                managementMode, null, false);

        List<Dto0_ContractMaster> all = resp.getContent() != null ? resp.getContent() : Collections.emptyList();

        return all.stream()
                .filter(c -> c.getPaymentCycle() != null && allowedCycles.contains(c.getPaymentCycle()))
                .collect(Collectors.toList());
    }


    /**
     * 월별업적현황 - ContractService 위임, 집계는 프론트에서 처리
     * 프론트에서 업적년월(contractDate YYYYMM) 기준으로 그룹핑하여 보험사별 건수/보험료 집계
     */
    @GetMapping("/monthly-performance/contracts")
    public List<Dto0_ContractMaster> getMonthlyPerformanceContracts(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String dataSource) {

        String managementMode = "1";

        // insurerType → insurerCode prefix 변환 (생보=ISR1, 손보=ISR2)
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }

        // employeeCode → 본사DATA=수금사원, 사업단DATA=모집사원
        String recruitEmpCode = "saeobdan".equals(dataSource) ? employeeCode : null;
        String collectionEmpCode = "saeobdan".equals(dataSource) ? null : employeeCode;


        ResponseContractMasterPage resp = statsService.searchContractsResponse(
                resolvedInsurerCode,    // insuranceCompanyCode
                null,                   // policyNumber
                contractDateFrom,       // contractDateFrom
                contractDateTo,         // contractDateTo
                contractStatus,         // contractStatus
                null,                   // contractorName
                null,                   // insuredName
                recruitEmpCode,         // recruitEmployeeCode
                collectionEmpCode,      // collectionEmployeeCode
                productType,            // contractType (장기/일반/자동차)
                null,                   // insuranceTypeCode
                null,                   // productGroup
                storeCode,              // storeCode
                null,                   // collectionStatus
                null,                   // contractTransferType
                paymentMethod,          // paymentMethod
                null,                   // lastPaymentMonthFrom
                null,                   // lastPaymentMonthTo
                managementMode,         // managementMode
                null,                   // employeeStatus
                false);                 // includeClosedDismissed

        return resp.getContent() != null ? resp.getContent() : Collections.emptyList();
    }


    /**
     * 업적총괄 - 계약 + 재적사원 조회 → 서버 집계 후 반환
     * bonsa(본사DATA) → managementMode='1'(수금사원), saeobdan(사업단DATA) → managementMode='2'(모집사원)
     */
    @GetMapping("/performance-summary")
    public List<Map<String, Object>> getPerformanceSummary(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String orgLevel,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String includeSubOrg,
            @RequestParam(required = false) String dataSource) {

        // --- 1. 계약 조회 ---
        // MegaNet은 본사DATA/사업단DATA 모두 수금사원코드 기준으로 조회
        String resolvedInsurerCode = insurerCode;
        if ((resolvedInsurerCode == null || resolvedInsurerCode.isEmpty()) && insurerType != null) {
            if ("생보".equals(insurerType)) resolvedInsurerCode = "ISR1";
            else if ("손보".equals(insurerType)) resolvedInsurerCode = "ISR2";
        }
        boolean isBonsa = !"saeobdan".equals(dataSource);
        // SP는 모집사원코드만 있는 테이블(계약_장기신계약업로드) 사용 → 모집 기준
        // Java는 계약마스터 사용(수금+모집 둘 다 있음) → 본사=수금, 사업단=모집 분기
        String managementMode = isBonsa ? "1" : "2"; // 본사=수금사원, 사업단=모집사원
        String recruitEmpCode = isBonsa ? null : employeeCode;
        String collectionEmpCode = isBonsa ? employeeCode : null;
        ResponseContractMasterPage resp = statsService.searchContractsResponse(
                resolvedInsurerCode, null, contractDateFrom, contractDateTo,
                contractStatus, null, null, recruitEmpCode, collectionEmpCode,
                productType, null, null, storeCode, null, null,
                paymentMethod, null, null, managementMode, null, false);

        List<Dto0_ContractMaster> contracts = resp.getContent() != null ? resp.getContent() : Collections.emptyList();

        // 사원명 필터 (수금사원 기준)
        if (employeeName != null && !employeeName.isEmpty()) {
            final String nameFilter = employeeName;
            contracts = contracts.stream().filter(c -> {
                String n = c.getCollectionEmployeeName();
                return n != null && n.contains(nameFilter);
            }).collect(Collectors.toList());
        }

        // --- 1-2. 전월 계약 조회 (SP: UFN_GET_SALES_RESULT_ONLYLONG 전월='정산') ---
        List<Dto0_ContractMaster> prevContracts = Collections.emptyList();
        String[] prevDates = calcPrevMonthDates(contractDateFrom);
        if (prevDates != null) {
            ResponseContractMasterPage prevResp = statsService.searchContractsResponse(
                    resolvedInsurerCode, null, prevDates[0], prevDates[1],
                    contractStatus, null, null, recruitEmpCode, collectionEmpCode,
                    productType, null, null, storeCode, null, null,
                    paymentMethod, null, null, managementMode, null, false);
            prevContracts = prevResp.getContent() != null ? prevResp.getContent() : Collections.emptyList();
            if (employeeName != null && !employeeName.isEmpty()) {
                final String nf = employeeName;
                prevContracts = prevContracts.stream().filter(c -> {
                    String n = c.getCollectionEmployeeName();
                    return n != null && n.contains(nf);
                }).collect(Collectors.toList());
            }
        }

        // --- 2. 재직 사원 조회 ---
        // MegaNet은 종료일자의 월도(LEFT(@종료일자,6))만 사용하여 재적인원 계산
        // F_재적기준(점포코드, LEFT(@종료일자,6)) + 사원구분='영업사원' + 집계대상='Y'
        String resolvedStore = (storeCode != null && !storeCode.isEmpty()) ? storeCode : "0000000010";
        String dateToClean = contractDateTo != null ? contractDateTo.replace("-", "") : null;
        String monthTo = (dateToClean != null && dateToClean.length() >= 6) ? dateToClean.substring(0, 6) : null;

        List<SyClosingEmployeeMaster> orgEmployees;
        String empTypeFilter = "영업사원";
        if (monthTo != null) {
            orgEmployees = closingDataCacheService.getOrgEmployeesForMonth(resolvedStore, monthTo, empTypeFilter);
            // MegaNet 업적총괄: 후보자(재직구분명='후보자') 제외 — 재적인원에 포함하지 않음
            orgEmployees = orgEmployees.stream()
                    .filter(e -> !"후보자".equals(e.getEmploymentTypeName()))
                    .collect(Collectors.toList());
        } else {
            Set<String> empCodes = closingDataCacheService.getOrgEmployeeCodes(resolvedStore, false);
            orgEmployees = new ArrayList<>();
            for (String code : empCodes) {
                SyClosingEmployeeMaster e = closingDataCacheService.getEmployee(code);
                if (e != null) orgEmployees.add(e);
            }
        }

        // --- 3. 집계 ---
        String level = (orgLevel != null && !orgLevel.isEmpty()) ? orgLevel : "사업단";
        return aggregatePerformanceSummary(contracts, prevContracts, orgEmployees, level, isBonsa);
    }

    // ── 업적총괄 서버 집계 ──

    /**
     * 월납화보험료 계산
     */
    private long calcMonthlyPremium(Dto0_ContractMaster c) {
        long premium = c.getOriginalPremium() != null ? c.getOriginalPremium() : 0;
        String cycle = c.getPaymentCycle() != null ? c.getPaymentCycle() : "";
        int divisor;
        switch (cycle) {
            case "월납":
                divisor = 1;
                break;
            case "2월납":
                divisor = 2;
                break;
            case "3월납":
                divisor = 3;
                break;
            case "6월납":
                divisor = 6;
                break;
            case "연납":
            case "년납":
                divisor = 12;
                break;
            default:
                return 0; // 일시납 등
        }
        return Math.round((double) premium / divisor);
    }

    // 메트릭 인덱스 상수
    private static final int L_CNT = 0, L_MO = 1, L_FI = 2, L_MI = 3;
    private static final int N_CNT = 4, N_MO = 5, N_FI = 6, N_MI = 7;
    private static final int A_CNT = 8, A_PRM = 9, G_CNT = 10, G_PRM = 11;
    // 생보 보종별 초회보험료 (12~21)
    private static final int LPT_WHOLE = 12, LPT_PROTECT = 13, LPT_CI = 14, LPT_EXEC = 15, LPT_TERM = 16;
    private static final int LPT_ANNUITY = 17, LPT_ANN_SAV = 18, LPT_VAR_WHOLE = 19, LPT_VUL = 20, LPT_VA = 21;
    // 손보 보종별 초회보험료 (22~25)
    private static final int NPT_PROTECT = 22, NPT_ANNUITY = 23, NPT_PROPERTY = 24, NPT_SAVINGS = 25;
    private static final int METRICS_LEN = 26;

    /**
     * 계약 1건 → 메트릭 배열에 누적
     */
    private void addContractMetrics(long[] m, Dto0_ContractMaster c) {
        String isr = c.getInsuranceCompanyCode() != null ? c.getInsuranceCompanyCode() : "";
        String ct = c.getContractType() != null ? c.getContractType() : "";
        long premium = c.getFirstPremium() != null ? c.getFirstPremium() : 0;
        long monthlyP = calcMonthlyPremium(c);
        long monthlyIns = c.getMonthlyPremium() != null ? c.getMonthlyPremium() : 0;
        String pg = c.getProductGroup() != null ? c.getProductGroup().trim() : "";

        if ("자동차".equals(ct)) {
            m[A_CNT]++;
            m[A_PRM] += premium;
        } else if ("일반".equals(ct)) {
            m[G_CNT]++;
            m[G_PRM] += premium;
        } else if (isr.startsWith("ISR1")) {
            m[L_CNT]++;
            m[L_FI] += premium;
            m[L_MO] += monthlyP;
            m[L_MI] += monthlyIns;
            // 생보 보종별 초회보험료
            switch (pg) {
                case "종신":
                    m[LPT_WHOLE] += premium;
                    break;
                case "보장":
                    m[LPT_PROTECT] += premium;
                    break;
                case "CI":
                    m[LPT_CI] += premium;
                    break;
                case "경영인정기":
                    m[LPT_EXEC] += premium;
                    break;
                case "정기":
                    m[LPT_TERM] += premium;
                    break;
                case "연금":
                    m[LPT_ANNUITY] += premium;
                    break;
                case "연금저축":
                    m[LPT_ANN_SAV] += premium;
                    break;
                case "변액종신":
                    m[LPT_VAR_WHOLE] += premium;
                    break;
                case "VUL":
                    m[LPT_VUL] += premium;
                    break;
                case "VA":
                    m[LPT_VA] += premium;
                    break;
            }
        } else if (isr.startsWith("ISR2")) {
            m[N_CNT]++;
            m[N_FI] += premium;
            m[N_MO] += monthlyP;
            m[N_MI] += monthlyIns;
            // 손보 보종별 초회보험료
            switch (pg) {
                case "보장":
                    m[NPT_PROTECT] += premium;
                    break;
                case "연금":
                    m[NPT_ANNUITY] += premium;
                    break;
                case "재물":
                    m[NPT_PROPERTY] += premium;
                    break;
                case "저축":
                    m[NPT_SAVINGS] += premium;
                    break;
            }
        }
    }

    /**
     * 메트릭 배열 합산
     */
    private void addArrays(long[] target, long[] source) {
        for (int i = 0; i < target.length; i++) target[i] += source[i];
    }

    /**
     * Map에 메트릭 필드 삽입
     */
    private void putMetrics(Map<String, Object> row, long[] m) {
        row.put("lifeCount", m[L_CNT]);
        row.put("lifeMonthlyPremium", m[L_MO]);
        row.put("lifeFirstPremium", m[L_FI]);
        row.put("lifeMonthlyInsurance", m[L_MI]);
        // 생보 보종별 초회보험료
        row.put("lifeWholeLife", m[LPT_WHOLE]);
        row.put("lifeProtection", m[LPT_PROTECT]);
        row.put("lifeCi", m[LPT_CI]);
        row.put("lifeExecutive", m[LPT_EXEC]);
        row.put("lifeTerm", m[LPT_TERM]);
        row.put("lifeAnnuity", m[LPT_ANNUITY]);
        row.put("lifeAnnuitySavings", m[LPT_ANN_SAV]);
        row.put("lifeVariableWholeLife", m[LPT_VAR_WHOLE]);
        row.put("lifeVul", m[LPT_VUL]);
        row.put("lifeVa", m[LPT_VA]);
        row.put("nonLifeCount", m[N_CNT]);
        row.put("nonLifeMonthlyPremium", m[N_MO]);
        row.put("nonLifeFirstPremium", m[N_FI]);
        row.put("nonLifeMonthlyInsurance", m[N_MI]);
        // 손보 보종별 초회보험료
        row.put("nonLifeProtection", m[NPT_PROTECT]);
        row.put("nonLifeAnnuity", m[NPT_ANNUITY]);
        row.put("nonLifeProperty", m[NPT_PROPERTY]);
        row.put("nonLifeSavings", m[NPT_SAVINGS]);
        row.put("autoCount", m[A_CNT]);
        row.put("autoPremium", m[A_PRM]);
        row.put("generalCount", m[G_CNT]);
        row.put("generalPremium", m[G_PRM]);
    }

    /** 전월 메트릭 필드 삽입 */
    private void putPrevMetrics(Map<String, Object> row, long[] m) {
        row.put("prevLifeCount", m[L_CNT]);
        row.put("prevLifeFirstPremium", m[L_FI]);
        row.put("prevNonLifeCount", m[N_CNT]);
        row.put("prevNonLifeFirstPremium", m[N_FI]);
        row.put("prevAutoCount", m[A_CNT]);
        row.put("prevAutoPremium", m[A_PRM]);
        row.put("prevGeneralCount", m[G_CNT]);
        row.put("prevGeneralPremium", m[G_PRM]);
    }

    /** 보험사별 breakdown 필드 삽입 (사업단 전용) */
    private void putInsurerBreakdown(Map<String, Object> row, Map<String, Long> breakdown) {
        if (breakdown == null || breakdown.isEmpty()) return;
        for (Map.Entry<String, Long> e : breakdown.entrySet()) {
            row.put(e.getKey(), e.getValue());
        }
    }

    /** 보험사별 보종 초회보험료 누적 */
    private void addInsurerBreakdown(Map<String, Long> map, Dto0_ContractMaster c) {
        String insurerName = c.getInsuranceCompanyName();
        if (insurerName == null || insurerName.isEmpty()) return;
        String isr = c.getInsuranceCompanyCode() != null ? c.getInsuranceCompanyCode() : "";
        String pg = c.getProductGroup() != null ? c.getProductGroup().trim() : "";
        long premium = c.getFirstPremium() != null ? c.getFirstPremium() : 0;
        if (premium == 0) return;
        String suffix;
        if (isr.startsWith("ISR1")) {
            switch (pg) {
                case "종신": suffix = "종신보험료"; break;
                case "보장": suffix = "보장보험료"; break;
                case "CI": suffix = "CI보험료"; break;
                case "경영인정기": suffix = "경영인정기보험료"; break;
                case "정기": suffix = "정기보험료"; break;
                case "연금": suffix = "연금보험료"; break;
                case "연금저축": suffix = "연금저축보험료"; break;
                case "변액종신": suffix = "변액종신보험료"; break;
                case "VUL": suffix = "VUL보험료"; break;
                case "VA": suffix = "VA보험료"; break;
                default: return;
            }
        } else if (isr.startsWith("ISR2")) {
            switch (pg) {
                case "연금": suffix = "연금보험료"; break;
                case "저축": suffix = "저축보험료"; break;
                case "보장": suffix = "보장보험료"; break;
                case "재물": suffix = "재물보험료"; break;
                default: return;
            }
        } else {
            return;
        }
        map.merge(insurerName + "_" + suffix, premium, Long::sum);
    }

    /** 전월 날짜 범위 계산 */
    private String[] calcPrevMonthDates(String contractDateFrom) {
        if (contractDateFrom == null) return null;
        String clean = contractDateFrom.replace("-", "");
        if (clean.length() < 6) return null;
        try {
            int year = Integer.parseInt(clean.substring(0, 4));
            int month = Integer.parseInt(clean.substring(4, 6));
            month--;
            if (month < 1) { month = 12; year--; }
            java.time.YearMonth ym = java.time.YearMonth.of(year, month);
            String prevFrom = String.format("%04d%02d01", year, month);
            String prevTo = String.format("%04d%02d%02d", year, month, ym.lengthOfMonth());
            return new String[]{prevFrom, prevTo};
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * 조직키 생성 — orgLevel에 따라 조직 계층 깊이 결정
     */
    private String empOrgKey(SyClosingEmployeeMaster e, String orgLevel) {
        String bu = e.getBusinessUnitName() != null ? e.getBusinessUnitName().trim() : "";
        String hq = e.getHeadquartersName() != null ? e.getHeadquartersName().trim() : "";
        String br = e.getSubBranchName() != null ? e.getSubBranchName().trim() : "";
        String ct = e.getName() != null ? e.getName().trim() : "";        // 센터명
        String tm = e.getTeamName() != null ? e.getTeamName().trim() : "";

        // 사업단이 비어있으면 직상점포코드로 점포명 조회하여 대체
        if (bu.isEmpty()) {
            String directStore = e.getDirectStoreCode();
            if (directStore != null && !directStore.isEmpty()) {
                String storeName = closingDataCacheService.getStoreName(directStore);
                if (storeName != null && !storeName.isEmpty()) bu = storeName;
            }
        }

        switch (orgLevel) {
            case "사업단":
                return bu.isEmpty() ? "(미분류)" : bu;
            case "본부":
                return (bu.isEmpty() ? "(미분류)" : bu) + "|" + (hq.isEmpty() ? bu : hq);
            case "지점":
                return (bu.isEmpty() ? "(미분류)" : bu) + "|" + hq + "|" + (br.isEmpty() ? hq : br);
            case "센터":
                return bu + "|" + hq + "|" + br + "|" + (ct.isEmpty() ? br : ct);
            case "팀":
                return bu + "|" + hq + "|" + br + "|" + ct + "|" + (tm.isEmpty() ? ct : tm);
            default:
                return bu.isEmpty() ? "(미분류)" : bu;
        }
    }

    /**
     * 조직그룹 — 재적/가동 Set + 메트릭
     */
    private static class OrgGroup {
        final Set<String> total = new HashSet<>();
        final Set<String> active = new HashSet<>();
        final long[] metrics = new long[METRICS_LEN];
        final Set<String> prevActive = new HashSet<>();
        final long[] prevMetrics = new long[METRICS_LEN];
        final Map<String, Long> insurerBreakdown = new LinkedHashMap<>();
    }

    /**
     * 계약 + 사원 → 조직별 집계 행
     */
    private List<Map<String, Object>> aggregatePerformanceSummary(
            List<Dto0_ContractMaster> contracts,
            List<Dto0_ContractMaster> prevContracts,
            List<SyClosingEmployeeMaster> orgEmployees,
            String orgLevel, boolean isBonsa) {

        // 1. 당월 사원별 계약 메트릭 (수금사원코드 기준 — MegaNet 동일)
        Map<String, long[]> contractEmpMap = new HashMap<>();
        Map<String, Map<String, Long>> empInsurerMap = new HashMap<>();
        for (Dto0_ContractMaster c : contracts) {
            String empCode = c.getCollectionEmployeeCode();
            if (empCode == null || empCode.isEmpty()) continue;
            long[] m = contractEmpMap.computeIfAbsent(empCode, k -> new long[METRICS_LEN]);
            addContractMetrics(m, c);
            if (!isBonsa) {
                addInsurerBreakdown(empInsurerMap.computeIfAbsent(empCode, k -> new LinkedHashMap<>()), c);
            }
        }

        // 전월 사원별 계약 메트릭
        Map<String, long[]> prevContractEmpMap = new HashMap<>();
        for (Dto0_ContractMaster c : prevContracts) {
            String empCode = c.getCollectionEmployeeCode();
            if (empCode == null || empCode.isEmpty()) continue;
            long[] m = prevContractEmpMap.computeIfAbsent(empCode, k -> new long[METRICS_LEN]);
            addContractMetrics(m, c);
        }

        // FC 레벨: 사원별 1행
        if ("FC".equals(orgLevel)) {
            List<Map<String, Object>> rows = new ArrayList<>();
            for (SyClosingEmployeeMaster emp : orgEmployees) {
                long[] m = contractEmpMap.getOrDefault(emp.getEmployeeCode(), new long[METRICS_LEN]);
                long[] pm = prevContractEmpMap.getOrDefault(emp.getEmployeeCode(), new long[METRICS_LEN]);
                boolean isActive = contractEmpMap.containsKey(emp.getEmployeeCode());
                boolean isPrevActive = prevContractEmpMap.containsKey(emp.getEmployeeCode());
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("buName", safe(emp.getBusinessUnitName()));
                row.put("hqName", safe(emp.getHeadquartersName()));
                row.put("brName", safe(emp.getSubBranchName()));
                row.put("ctName", safe(emp.getName()));
                row.put("tmName", safe(emp.getTeamName()));
                row.put("storeName", emp.getEmployeeName());
                row.put("employeeCode", emp.getEmployeeCode());
                row.put("employeeName", emp.getEmployeeName());
                row.put("headCountTotal", 1);
                row.put("headCountActive", isActive ? 1 : 0);
                row.put("prevActive", isPrevActive ? 1 : 0);
                row.put("activeRate", isActive ? "100.0" : "0.0");
                putMetrics(row, m);
                putPrevMetrics(row, pm);
                putInsurerBreakdown(row, empInsurerMap.get(emp.getEmployeeCode()));
                rows.add(row);
            }
            rows.sort(Comparator.comparing((Map<String, Object> r) -> str(r, "buName"))
                    .thenComparing(r -> str(r, "hqName"))
                    .thenComparing(r -> str(r, "employeeName")));
            return rows;
        }

        // 2. 조직 레벨 집계
        Map<String, OrgGroup> orgGrouped = new LinkedHashMap<>();

        // 재직 사원 → 재적인원
        for (SyClosingEmployeeMaster emp : orgEmployees) {
            String key = empOrgKey(emp, orgLevel);
            OrgGroup g = orgGrouped.computeIfAbsent(key, k -> new OrgGroup());
            g.total.add(emp.getEmployeeCode());
            long[] empMetrics = contractEmpMap.get(emp.getEmployeeCode());
            if (empMetrics != null) {
                g.active.add(emp.getEmployeeCode());
                addArrays(g.metrics, empMetrics);
            }
            long[] prevEmpMetrics = prevContractEmpMap.get(emp.getEmployeeCode());
            if (prevEmpMetrics != null) {
                g.prevActive.add(emp.getEmployeeCode());
                addArrays(g.prevMetrics, prevEmpMetrics);
            }
            Map<String, Long> empInsurer = empInsurerMap.get(emp.getEmployeeCode());
            if (empInsurer != null) {
                for (Map.Entry<String, Long> ie : empInsurer.entrySet()) {
                    g.insurerBreakdown.merge(ie.getKey(), ie.getValue(), Long::sum);
                }
            }
        }

        // orgEmployees(재적)에 없는 계약 사원 → 메트릭만 기존 조직그룹에 배분 (인원수 미포함)
        // MegaNet F_재적기준은 재적 스냅샷 사원만 인원수에 포함하므로 비스냅샷 사원은 제외
        Set<String> allOrgEmpCodes = new HashSet<>();
        for (OrgGroup g : orgGrouped.values()) {
            allOrgEmpCodes.addAll(g.total);
        }
        for (Map.Entry<String, long[]> entry : contractEmpMap.entrySet()) {
            if (!allOrgEmpCodes.contains(entry.getKey())) {
                SyClosingEmployeeMaster cachedEmp = closingDataCacheService.getEmployee(entry.getKey());
                if (cachedEmp != null) {
                    String key = empOrgKey(cachedEmp, orgLevel);
                    OrgGroup g = orgGrouped.get(key);
                    if (g != null) {
                        addArrays(g.metrics, entry.getValue());
                        Map<String, Long> ei = empInsurerMap.get(entry.getKey());
                        if (ei != null) {
                            for (Map.Entry<String, Long> ie : ei.entrySet()) {
                                g.insurerBreakdown.merge(ie.getKey(), ie.getValue(), Long::sum);
                            }
                        }
                    }
                }
            }
        }
        for (Map.Entry<String, long[]> entry : prevContractEmpMap.entrySet()) {
            if (!allOrgEmpCodes.contains(entry.getKey())) {
                SyClosingEmployeeMaster cachedEmp = closingDataCacheService.getEmployee(entry.getKey());
                if (cachedEmp != null) {
                    String key = empOrgKey(cachedEmp, orgLevel);
                    OrgGroup g = orgGrouped.get(key);
                    if (g != null) {
                        addArrays(g.prevMetrics, entry.getValue());
                    }
                }
            }
        }

        // 3. 결과 행 생성
        List<Map<String, Object>> rows = new ArrayList<>();
        for (Map.Entry<String, OrgGroup> entry : orgGrouped.entrySet()) {
            String key = entry.getKey();
            OrgGroup g = entry.getValue();
            String[] parts = key.split("\\|", -1);
            int total = g.total.size();
            int active = g.active.size();

            Map<String, Object> row = new LinkedHashMap<>();
            row.put("buName", parts.length > 0 ? parts[0] : "");
            row.put("hqName", parts.length > 1 ? parts[1] : "");
            row.put("brName", parts.length > 2 ? parts[2] : "");
            row.put("ctName", parts.length > 3 ? parts[3] : "");
            row.put("tmName", parts.length > 4 ? parts[4] : "");
            row.put("storeName", parts[parts.length - 1]);
            row.put("headCountTotal", total);
            int prevActiveCount = g.prevActive.size();
            row.put("headCountActive", active);
            row.put("prevActive", prevActiveCount);
            row.put("activeRate", total > 0 ? String.format("%.1f", (double) active / total * 100) : "0.0");
            putMetrics(row, g.metrics);
            putPrevMetrics(row, g.prevMetrics);
            putInsurerBreakdown(row, g.insurerBreakdown);
            rows.add(row);
        }

        rows.sort((a, b) -> {
            int c = naturalCompare(str(a, "buName"), str(b, "buName"));
            if (c != 0) return c;
            c = naturalCompare(str(a, "hqName"), str(b, "hqName"));
            if (c != 0) return c;
            return naturalCompare(str(a, "storeName"), str(b, "storeName"));
        });
        return rows;
    }

    private String str(Map<String, Object> m, String key) {
        Object v = m.get(key);
        return v != null ? v.toString() : "";
    }

    /**
     * null → 빈문자열 변환 (UI에 "null" 텍스트 표시 방지)
     */
    private String safe(String v) {
        return v != null ? v.trim() : "";
    }

    /**
     * 자연정렬 — 숫자 부분을 수치 비교 (씨제이1본부 < 씨제이2본부 < 씨제이11본부)
     */
    private int naturalCompare(String a, String b) {
        if (a == null) a = "";
        if (b == null) b = "";
        int i = 0, j = 0;
        while (i < a.length() && j < b.length()) {
            char ca = a.charAt(i), cb = b.charAt(j);
            if (Character.isDigit(ca) && Character.isDigit(cb)) {
                long numA = 0, numB = 0;
                while (i < a.length() && Character.isDigit(a.charAt(i))) {
                    numA = numA * 10 + (a.charAt(i) - '0');
                    i++;
                }
                while (j < b.length() && Character.isDigit(b.charAt(j))) {
                    numB = numB * 10 + (b.charAt(j) - '0');
                    j++;
                }
                if (numA != numB) return Long.compare(numA, numB);
            } else {
                if (ca != cb) return Character.compare(ca, cb);
                i++;
                j++;
            }
        }
        return Integer.compare(a.length(), b.length());
    }
}
