package com.appdoggaebi.megaliferootback.stats.service;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterQdslRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterGaQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.RichInsuranceCompanyByPaymentStandardQdslRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;


import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import jakarta.annotation.PostConstruct;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;


@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StatsService {

    /**
     * 보험사명 캐시 (서버 시작 시 1회 로드)
     */
    private volatile Map<String, String> insuranceNameCache;

    /**
     * 보종코드 → 상품종류 캐시 (SY_HRCODE CL_CODE='IS22', STR_RELATION5)
     */
    private volatile Map<String, String> productTypeCache;

    private final ContractMasterQdslRepository contractMasterQdslRepository;
    private final ContractMasterGaQdslRepository contractMasterGaQdslRepository;
    /**
     * 조직 필터 공통 서비스 — ClosingDataCacheService (마감 스냅샷 캐시 기반)
     */
    private final ClosingDataCacheService closingDataCacheService;
    private final RichInsuranceCompanyByPaymentStandardQdslRepository richInsuranceCompanyRepository;
    private final JdbcTemplate jdbcTemplate;

    @PostConstruct
    void initCaches() {
        insuranceNameCache = Collections.unmodifiableMap(loadInsuranceNameMap());
        log.info("보험사명 캐시 초기화 완료: {}건", insuranceNameCache.size());
        productTypeCache = Collections.unmodifiableMap(loadProductTypeMap());
        log.info("상품종류 캐시 초기화 완료: {}건", productTypeCache.size());
        ensurePerformanceIndexes();
    }

    /**
     * 성능 최적화 인덱스 생성 (이미 존재하면 무시)
     */
    private void ensurePerformanceIndexes() {
        String[][] indexes = {
                {"idx_유지율03_산출년월_모집사원", "계약_유지율_03_보험사별", "산출년월, 모집사원코드"},
                {"idx_유지율03GO_산출년월_모집사원", "계약_유지율_03_보험사별_고액계약", "산출년월, 모집사원코드"},
                // 계약마스터 — 조직필터 IN절 성능 최적화
                {"idx_계약마스터_수금사원코드", "계약마스터", "수금사원코드"},
                {"idx_계약마스터_모집사원코드", "계약마스터", "모집사원코드"},
                {"idx_계약마스터_계약일자_수금사원", "계약마스터", "계약일자, 수금사원코드"},
                {"idx_계약마스터_계약일자_모집사원", "계약마스터", "계약일자, 모집사원코드"},
                // 보험상품비교설명확인서 — 날짜+사원 필터 최적화
                {"idx_확인서목록_신청일자_사원", "보험상품비교설명확인서_목록", "신청일자, 설계사원코드"},
                // 보험상품비교설명확인서 — 사원코드 IN절 조회 최적화 (사원코드 선행)
                {"idx_확인서목록_사원_신청일자", "보험상품비교설명확인서_목록", "설계사원코드, 신청일자"},
                // 계약마스터 — 최종납입월도 (미유지 조회용)
                {"idx_계약마스터_최종납입월도", "계약마스터", "최종납입월도"},
                // 계약마스터_GA — 조직필터 IN절 성능 최적화
                {"idx_계약마스터GA_수금사원코드", "계약마스터_GA", "수금사원코드"},
                {"idx_계약마스터GA_모집사원코드", "계약마스터_GA", "모집사원코드"},
                {"idx_계약마스터GA_계약일자_수금사원", "계약마스터_GA", "계약일자, 수금사원코드"},
                {"idx_계약마스터GA_계약일자_모집사원", "계약마스터_GA", "계약일자, 모집사원코드"},
                // 계약상태이력 — 환산P 복원 쿼리 최적화
                {"idx_계약상태이력_보험사_증권", "계약상태이력", "보험사코드, 증권번호, 일련번호"},
        };
        for (String[] idx : indexes) {
            try {
                jdbcTemplate.execute(
                        "IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = '" + idx[0] + "') " +
                                "CREATE NONCLUSTERED INDEX " + idx[0] + " ON dbo." + idx[1] + " (" + idx[2] + ")"
                );
                log.info("인덱스 확인/생성 완료: {}", idx[0]);
            } catch (Exception e) {
                log.warn("인덱스 생성 실패 (무시): {} — {}", idx[0], e.getMessage());
            }
        }
        // 계약마스터_GA: 31컬럼/24컬럼짜리 비정상 커버링 인덱스 제거
        // 테이블(87컬럼)과 거의 같은 크기의 인덱스 → 버퍼 풀 오염 + I/O 낭비
        for (String badIdx : new String[]{"idx_계약마스터_GA_계약일자", "idx_계약마스터_GA_계약일자_0211"}) {
            try {
                jdbcTemplate.execute(
                        "IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = '" + badIdx + "' AND object_id = OBJECT_ID('계약마스터_GA')) " +
                                "DROP INDEX " + badIdx + " ON dbo.계약마스터_GA"
                );
                log.info("비정상 인덱스 삭제 완료: {}", badIdx);
            } catch (Exception e) {
                log.warn("인덱스 삭제 실패 (무시): {} — {}", badIdx, e.getMessage());
            }
        }
    }

    // ========== Response 반환 메서드 ==========

    /**
     * 계약마스터 목록 조회 - Response 반환
     */
    public ResponseContractMasterPage searchContractsResponse(
            String insuranceCompanyCode,
            String policyNumber,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String contractorName,
            String insuredName,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String productGroup,
            String storeCode,
            String collectionStatus,
            String contractTransferType,
            String paymentMethod,
            String lastPaymentMonthFrom,
            String lastPaymentMonthTo,
            String managementMode,
            String employeeStatus,
            boolean includeClosedDismissed) {

        ResponseContractMasterPage response = new ResponseContractMasterPage();
        try {
            long t0 = System.currentTimeMillis();

            // 조직필터: BFS 하위 점포코드 + 최신 마감 월도 → DB 서브쿼리
            Set<String> orgStoreCodes = getOrgStoreCodes(storeCode);
            String latestMonth = closingDataCacheService.getLatestMonth();

            // ContractMaster만 조회 (GA 제외 — MegaNet 통계 SP는 계약마스터만 사용, GA는 100% 원수사미응답)
            List<ContractMaster> allResults = contractMasterQdslRepository.search(
                    insuranceCompanyCode, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractorName, insuredName,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productGroup,
                    collectionStatus, contractTransferType,
                    lastPaymentMonthFrom, lastPaymentMonthTo,
                    managementMode, orgStoreCodes, latestMonth);

            long t1 = System.currentTimeMillis();
            log.info("[PERF] searchContractsAll (CM only): {}ms, {}건", t1 - t0, allResults.size());
            long t2 = t1;

            // DTO 변환
            List<Dto0_ContractMaster> dtoList = new ArrayList<>(allResults.size());
            for (ContractMaster cm : allResults) {
                dtoList.add(new Dto0_ContractMaster(cm));
            }

            boolean useRecruitForOrg = "2".equals(managementMode);
            enrichDtoList(dtoList, contractDateFrom, useRecruitForOrg);
            long t3 = System.currentTimeMillis();
            log.info("[PERF] enrichDtoList: {}ms, 총 {}건", t3 - t2, dtoList.size());
            log.info("[PERF] searchContractsResponse 전체: {}ms", t3 - t0);

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약마스터 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 사업단 모드: 계약마스터_GA 원본 테이블 조회 (GA_2V 뷰 대신 — 5개 JOIN 제거로 성능 개선)
     */
    public ResponseContractMasterPage searchGaContracts(
            String insuranceCompanyCode,
            String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus,
            String contractorName, String insuredName,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productGroup,
            String paymentMethod,
            String storeCode,
            String managementMode) {

        ResponseContractMasterPage response = new ResponseContractMasterPage();
        try {
            long t0 = System.currentTimeMillis();

            Set<String> orgStoreCodes = getOrgStoreCodes(storeCode);
            String latestMonth = closingDataCacheService.getLatestMonth();
            String resolvedMode = (managementMode != null && !managementMode.isEmpty()) ? managementMode : "1";
            String resolvedStatus = (contractStatus != null && !contractStatus.isEmpty()) ? contractStatus : null; // SP: 빈값이면 전체
            log.info("[DEBUG-GA] contractStatus입력={}, resolvedStatus={}, mode={}, latestMonth={}, 점포수={}, dateFrom={}, dateTo={}",
                    contractStatus, resolvedStatus, resolvedMode, latestMonth, orgStoreCodes != null ? orgStoreCodes.size() : 0, contractDateFrom, contractDateTo);

            List<ContractMasterGa> gaResults = contractMasterGaQdslRepository.search(
                    insuranceCompanyCode, policyNumber,
                    contractDateFrom, contractDateTo,
                    resolvedStatus, contractorName, insuredName,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productGroup,
                    paymentMethod, resolvedMode,
                    orgStoreCodes, latestMonth, false,
                    null, null, null, null, null, null);

            List<Dto0_ContractMaster> dtoList = gaResults.stream()
                    .map(Dto0_ContractMaster::new)
                    .collect(Collectors.toList());

            log.info("[DEBUG-GA] GA조회결과: {}건", gaResults.size());
            long lifeCount = dtoList.stream().filter(d -> d.getInsuranceCompanyCode() != null && d.getInsuranceCompanyCode().startsWith("ISR1")).count();
            log.info("[DEBUG-GA] DTO변환 후 생보: {}건, 전체: {}건", lifeCount, dtoList.size());

            boolean useRecruitForOrg = "2".equals(resolvedMode);
            enrichDtoList(dtoList, contractDateFrom, useRecruitForOrg);

            long t1 = System.currentTimeMillis();
            log.info("[PERF] searchGaContracts: {}ms, {}건", t1 - t0, dtoList.size());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약마스터_GA 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    // ========== Private helper methods ==========

    /**
     * 조직 필터용 하위 점포코드 조회 (BFS) — ClosingDataCacheService 인메모리 캐시.
     * @return null=조직필터 없음(전체), non-empty=하위 점포코드 Set
     */
    public Set<String> getOrgStoreCodes(String storeCode) {
        storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
        if (!StringUtils.hasText(storeCode)) return null;
        Set<String> storeCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
        return storeCodes.isEmpty() ? null : storeCodes;
    }

    /**
     * Dto0_ContractMaster 리스트에 사원명, 보험사명, 조직계층을 일괄 설정 (JOIN-like enrichment)
     */
    public void enrichDtoList(List<Dto0_ContractMaster> dtoList, String contractDateFrom, boolean useRecruitForOrg) {
        if (dtoList == null || dtoList.isEmpty()) return;
        long enrichT0 = System.currentTimeMillis();

        // 사원명 + 조직계층: ClosingDataCacheService 인메모리 캐시 사용 (DB 조회 제거)
        Map<String, String> insuranceNameMap = insuranceNameCache;

        // 환산P 복원: convertedP1stYear=0(또는 null)인 건 → 계약상태이력에서 최초 정상 이력의 환산P 사용
        // JDBC 네이티브 쿼리로 보험사코드별 그룹 분할 (OR 500개 패턴 제거)
        List<Dto0_ContractMaster> needsHistory = new ArrayList<>();
        for (Dto0_ContractMaster dto : dtoList) {
            if ((dto.getConvertedP1stYear() == null || dto.getConvertedP1stYear() == 0)
                    && dto.getInsuranceCompanyCode() != null && dto.getPolicyNumber() != null) {
                needsHistory.add(dto);
            }
        }
        Map<String, long[]> convertedPMap = Collections.emptyMap();
        if (!needsHistory.isEmpty()) {
            convertedPMap = fetchConvertedPremiumByJdbc(needsHistory);
        }
        long enrichT1 = System.currentTimeMillis();
        log.info("[PERF-ENRICH] 환산P복원 JDBC: {}ms, 대상 {}건, 결과 {}건",
                enrichT1 - enrichT0, needsHistory.size(), convertedPMap.size());

        // DTO enrichment
        for (Dto0_ContractMaster dto : dtoList) {
            // 사원명 (인메모리 캐시)
            String recruitName = closingDataCacheService.getEmployeeName(dto.getRecruitEmployeeCode());
            String collectionName = closingDataCacheService.getEmployeeName(dto.getCollectionEmployeeCode());
            dto.setRecruitEmployeeName(recruitName != null ? recruitName : "");
            dto.setCollectionEmployeeName(collectionName != null ? collectionName : "");

            // 보험사명
            dto.setInsuranceCompanyName(getInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));

            // 상품종류 (보종코드 → SY_HRCODE IS22 STR_RELATION5)
            if ((dto.getProductGroup() == null || dto.getProductGroup().isBlank())
                    && dto.getInsuranceTypeCode() != null) {
                String pt = productTypeCache.get(dto.getInsuranceTypeCode().trim());
                if (pt != null) dto.setProductGroup(pt);
            }

            // 조직계층 (인메모리 캐시 — 기본 수금사원, useRecruitForOrg=true면 모집사원 기준)
            String orgEmpCode = useRecruitForOrg ? dto.getRecruitEmployeeCode() : dto.getCollectionEmployeeCode();
            SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(orgEmpCode);
            if (ce != null) {
                dto.setBusinessUnitName(ce.getBusinessUnitName());
                dto.setHeadquartersName(ce.getHeadquartersName());
                dto.setSubBranchName(ce.getSubBranchName());
                dto.setCenterName(ce.getName());
                dto.setTeamName(ce.getTeamName());
            }

            // 환산P 복원 (계약마스터가 0이면 상태이력에서 복원)
            if (dto.getConvertedP1stYear() == null || dto.getConvertedP1stYear() == 0) {
                String key = dto.getInsuranceCompanyCode() + "|" + dto.getPolicyNumber();
                long[] cp = convertedPMap.get(key);
                if (cp != null) {
                    dto.setConvertedP1stYear(cp[0]);
                    if (dto.getConvertedP2ndYear() == null || dto.getConvertedP2ndYear() == 0) {
                        dto.setConvertedP2ndYear(cp[1]);
                    }
                    if (dto.getConvertedP3rdYear() == null || dto.getConvertedP3rdYear() == 0) {
                        dto.setConvertedP3rdYear(cp[2]);
                    }
                }
            }
        }
        log.info("[PERF-ENRICH] enrichDtoList 전체: {}ms, {}건", System.currentTimeMillis() - enrichT0, dtoList.size());
    }

    /**
     * 환산P 복원 — JDBC 네이티브 쿼리 (보험사코드별 IN절 그룹화)
     * OR 500개 패턴 대신, 보험사코드 그룹별로 증권번호 IN절 사용 → 인덱스 활용 가능
     * 반환: "보험사코드|증권번호" → [환산P1년차, 환산P2년차, 환산P3년차]
     */
    private Map<String, long[]> fetchConvertedPremiumByJdbc(List<Dto0_ContractMaster> needsHistory) {
        // 보험사코드별 그룹화
        Map<String, List<String>> byInsurer = new HashMap<>();
        for (Dto0_ContractMaster dto : needsHistory) {
            byInsurer.computeIfAbsent(dto.getInsuranceCompanyCode(), k -> new ArrayList<>())
                    .add(dto.getPolicyNumber());
        }

        Map<String, long[]> result = new HashMap<>();

        for (Map.Entry<String, List<String>> entry : byInsurer.entrySet()) {
            String insurerCode = entry.getKey();
            List<String> policyNumbers = entry.getValue();

            // 2000건씩 청크 (MSSQL 2100 제한)
            for (int i = 0; i < policyNumbers.size(); i += 2000) {
                List<String> chunk = policyNumbers.subList(i, Math.min(i + 2000, policyNumbers.size()));
                String placeholders = String.join(",", Collections.nCopies(chunk.size(), "?"));

                // MIN(일련번호) 기준 첫 이력의 환산P 가져오기 (서브쿼리)
                String sql = "SELECT h.보험사코드, h.증권번호, h.환산P_1차년도, h.환산P_2차년도, h.환산P_3차년도 "
                        + "FROM dbo.계약상태이력 h "
                        + "INNER JOIN ("
                        + "  SELECT 보험사코드, 증권번호, MIN(일련번호) as min_sn "
                        + "  FROM dbo.계약상태이력 "
                        + "  WHERE 보험사코드 = ? AND 증권번호 IN (" + placeholders + ") "
                        + "  AND 환산P_1차년도 > 0 "
                        + "  GROUP BY 보험사코드, 증권번호"
                        + ") sub ON h.보험사코드 = sub.보험사코드 AND h.증권번호 = sub.증권번호 AND h.일련번호 = sub.min_sn";

                Object[] params = new Object[1 + chunk.size()];
                params[0] = insurerCode;
                for (int j = 0; j < chunk.size(); j++) {
                    params[j + 1] = chunk.get(j);
                }

                try {
                    jdbcTemplate.query(sql, params, rs -> {
                        String key = rs.getString(1) + "|" + rs.getString(2);
                        long p1 = rs.getLong(3);
                        long p2 = rs.getLong(4);
                        long p3 = rs.getLong(5);
                        result.put(key, new long[]{p1, p2, p3});
                    });
                } catch (Exception e) {
                    log.warn("[PERF-ENRICH] 환산P JDBC 쿼리 실패 (insurerCode={}): {}", insurerCode, e.getMessage());
                }
            }
        }
        return result;
    }

    // ========== 보험사명 조회 공통 ==========

    private Map<String, String> loadInsuranceNameMap() {
        Map<String, String> map = new HashMap<>();
        // 리치_보험사별지급기준 테이블에서 ISR코드→보험사명 매핑 (가장 완전한 소스)
        try {
            List<Object[]> richNames = richInsuranceCompanyRepository.findDistinctInsuranceCodeAndName();
            for (Object[] row : richNames) {
                if (row[0] != null && row[1] != null) {
                    map.put(row[0].toString().trim(), row[1].toString().trim());
                }
            }
        } catch (Exception e) {
            log.debug("리치_보험사별지급기준 보험사명 조회 실패: {}", e.getMessage());
        }
        // 폴백: 증번관리 테이블
        if (map.isEmpty()) {
            try {
                contractMasterQdslRepository.findDistinctInsuranceCompanyNames()
                        .forEach(t -> {
                            String code = t.get(0, String.class);
                            String name = t.get(1, String.class);
                            if (code != null && name != null)
                                map.put(code.trim(), name.trim());
                        });
            } catch (Exception e) {
                log.debug("증번관리 보험사명 조회 실패: {}", e.getMessage());
            }
        }
        // 폴백: 증번관리2 테이블
        if (map.isEmpty()) {
            try {
                contractMasterQdslRepository.findDistinctInsuranceCompanyNames2()
                        .forEach(t -> {
                            String code = t.get(0, String.class);
                            String name = t.get(1, String.class);
                            if (code != null && name != null)
                                map.put(code.trim(), name.trim());
                        });
            } catch (Exception e) {
                log.debug("증번관리2 보험사명 조회 실패: {}", e.getMessage());
            }
        }
        return map;
    }

    private String getInsuranceCompanyName(Map<String, String> map, String code) {
        if (code == null) return "";
        String name = map.get(code);
        if (name == null) {
            for (Map.Entry<String, String> entry : map.entrySet()) {
                if (code.contains(entry.getKey()) || entry.getKey().contains(code)) {
                    return entry.getValue();
                }
            }
            return code;
        }
        return name;
    }

    /**
     * 보종코드 → 상품종류 맵 로드 (SY_HRCODE CL_CODE='IS22', STR_RELATION5)
     */
    private Map<String, String> loadProductTypeMap() {
        Map<String, String> map = new HashMap<>();
        try {
            jdbcTemplate.query(
                    "SELECT CD_CODE, STR_RELATION5 FROM SY_HRCODE WHERE CL_CODE = 'IS22' AND STR_RELATION5 IS NOT NULL AND STR_RELATION5 <> ''",
                    rs -> {
                        map.put(rs.getString(1).trim(), rs.getString(2).trim());
                    });
        } catch (Exception e) {
            log.warn("상품종류 캐시 로드 실패: {}", e.getMessage());
        }
        return map;
    }
}
