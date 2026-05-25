package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.contract.domain.dto.*;
import com.appdoggaebi.megaliferootback.contract.domain.entity.*;
import com.appdoggaebi.megaliferootback.contract.domain.response.*;
import com.appdoggaebi.megaliferootback.contract.repository.*;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import com.appdoggaebi.megaliferootback.commission.repository.RichInsuranceCompanyByPaymentStandardQdslRepository;
import com.appdoggaebi.megaliferootback.common.constants.InsuranceConstants;
import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterQdslRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;

import java.util.stream.Collectors;


@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ContractService {

    /**
     * 보험사명 캐시 (서버 시작 시 1회 로드)
     */
    private volatile Map<String, String> insuranceNameCache;

    /**
     * 유지율03 월별 캐시 — key: 산출년월, value: recruitEmployeeCode → List<Entity>
     */
    private volatile String retentionRate03CachedMonth;
    private volatile Map<String, List<ContractMaintenanceRate03InsuranceCompanyBy>> retentionRate03Cache;

    /**
     * 유지율03 고액계약 월별 캐시
     */
    private volatile String retentionRate03GOCachedMonth;
    private volatile Map<String, List<ContractMaintenanceRate03InsuranceCompanyByGOContract>> retentionRate03GOCache;

    private final ContractMasterQdslRepository contractMasterQdslRepository;
    private final ContractMasterGaQdslRepository contractMasterGaQueryRepository;
    private final ContractStatusHistoryQdslRepository contractStatusHistoryQdslRepository;
    private final CollectionInfoQdslRepository collectionInfoQdslRepository;
    private final CommissionShareHolderQdslRepository commissionShareHolderQdslRepository;
    private final ContractMaintenanceRate03QdslRepository contractMaintenanceRate03QdslRepository;
    private final ContractMaintenanceRate03GOContractQdslRepository contractMaintenanceRate03GOContractQdslRepository;
    private final ContractMaintenanceRateTypeByContractGGQdslRepository contractMaintenanceRateTypeByContractGGQdslRepository;
    private final InsuranceProductComparisonQdslRepository insuranceProductComparisonQdslRepository;
    private final EmployeeQdslRepository employeeRepository;
    private final StoreMasterQdslRepository storeMasterRepository;
    /**
     * 조직 필터 공통 서비스 — ClosingDataCacheService (마감 스냅샷 캐시 기반)
     */
    private final ClosingDataCacheService closingDataCacheService;
    private final RichInsuranceCompanyByPaymentStandardQdslRepository richInsuranceCompanyRepository;
    private final CollectionTransferHistoryQdslRepository collectionTransferHistoryQdslRepository;
    private final JdbcTemplate jdbcTemplate;
    private final PlatformTransactionManager transactionManager;

    /**
     * CM/GA 병렬 조회용 스레드풀 (2스레드)
     */
    private final ExecutorService parallelQueryExecutor = Executors.newFixedThreadPool(2);

    @PreDestroy
    void shutdownExecutor() {
        parallelQueryExecutor.shutdownNow();
    }

    @PostConstruct
    void initCaches() {
        insuranceNameCache = Collections.unmodifiableMap(loadInsuranceNameMap());
        log.info("보험사명 캐시 초기화 완료: {}건", insuranceNameCache.size());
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

    /**
     * 유지율03 캐시 조회 — 월도별 전체 로딩 + employeeCode 기준 Map 캐시
     */
    private Map<String, List<ContractMaintenanceRate03InsuranceCompanyBy>> getRetentionRate03Cache(String month) {
        if (month.equals(retentionRate03CachedMonth) && retentionRate03Cache != null) {
            return retentionRate03Cache;
        }
        long t = System.currentTimeMillis();
        List<ContractMaintenanceRate03InsuranceCompanyBy> all = contractMaintenanceRate03QdslRepository.search(month);
        Map<String, List<ContractMaintenanceRate03InsuranceCompanyBy>> map = new HashMap<>();
        for (ContractMaintenanceRate03InsuranceCompanyBy r : all) {
            map.computeIfAbsent(r.getRecruitEmployeeCode(), k -> new ArrayList<>()).add(r);
        }
        retentionRate03Cache = map;
        retentionRate03CachedMonth = month;
        log.info("[PERF-RR] 유지율03 캐시 로딩: {}ms, {}건 → {}명", System.currentTimeMillis() - t, all.size(), map.size());
        return map;
    }

    private Map<String, List<ContractMaintenanceRate03InsuranceCompanyByGOContract>> getRetentionRate03GOCache(String month) {
        if (month.equals(retentionRate03GOCachedMonth) && retentionRate03GOCache != null) {
            return retentionRate03GOCache;
        }
        long t = System.currentTimeMillis();
        List<ContractMaintenanceRate03InsuranceCompanyByGOContract> all = contractMaintenanceRate03GOContractQdslRepository.search(month);
        Map<String, List<ContractMaintenanceRate03InsuranceCompanyByGOContract>> map = new HashMap<>();
        for (ContractMaintenanceRate03InsuranceCompanyByGOContract r : all) {
            map.computeIfAbsent(r.getRecruitEmployeeCode(), k -> new ArrayList<>()).add(r);
        }
        retentionRate03GOCache = map;
        retentionRate03GOCachedMonth = month;
        log.info("[PERF-RR] 유지율03GO 캐시 로딩: {}ms, {}건 → {}명", System.currentTimeMillis() - t, all.size(), map.size());
        return map;
    }

    // searchContractsAll / searchContractsGaAll 래퍼 제거
    // → Repository.search() 직접 호출 (BooleanBuilder 조립은 Repository 내부)
    // 조직필터: getOrgStoreCodes() + latestMonth → DB 서브쿼리 방식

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
            boolean includeClosedDismissed,
            Pageable pageable) {

        ResponseContractMasterPage response = new ResponseContractMasterPage();
        try {
            long t0 = System.currentTimeMillis();

            // 조직필터: BFS 하위 점포코드 + 최신 마감 월도 → DB 서브쿼리
            Set<String> orgStoreCodes = getOrgStoreCodes(storeCode);
            String latestMonth = closingDataCacheService.getLatestMonth();

            // 1+2. ContractMaster + ContractMasterGa 병렬 조회
            TransactionTemplate txTemplate = new TransactionTemplate(transactionManager);
            txTemplate.setReadOnly(true);

            CompletableFuture<List<ContractMaster>> cmFuture = CompletableFuture.supplyAsync(() ->
                            txTemplate.execute(status -> contractMasterQdslRepository.search(
                                    insuranceCompanyCode, policyNumber,
                                    contractDateFrom, contractDateTo,
                                    contractStatus, contractorName, insuredName,
                                    recruitEmployeeCode, collectionEmployeeCode,
                                    contractType, insuranceTypeCode, productGroup,
                                    collectionStatus, contractTransferType,
                                    lastPaymentMonthFrom, lastPaymentMonthTo,
                                    managementMode, orgStoreCodes, latestMonth)),
                    parallelQueryExecutor);

            CompletableFuture<List<ContractMasterGa>> gaFuture = CompletableFuture.supplyAsync(() ->
                            txTemplate.execute(status -> contractMasterGaQueryRepository.search(
                                    insuranceCompanyCode, policyNumber,
                                    contractDateFrom, contractDateTo,
                                    contractStatus, contractorName, insuredName,
                                    recruitEmployeeCode, collectionEmployeeCode,
                                    contractType, insuranceTypeCode, productGroup,
                                    null, managementMode, orgStoreCodes, latestMonth, false,
                                    null, null, null, null, null, null)),
                    parallelQueryExecutor);

            List<ContractMaster> allResults = cmFuture.join();
            List<ContractMasterGa> gaResults = gaFuture.join();

            long t1 = System.currentTimeMillis();
            log.info("[PERF] searchContractsAll+GaAll 병렬: {}ms, CM={}건, GA={}건",
                    t1 - t0, allResults.size(), gaResults.size());
            long t2 = t1;

            // 3. DTO 변환 + UNION 합침 (ContractMaster 우선, composite key로 중복 제거)
            LinkedHashMap<String, Dto0_ContractMaster> merged = new LinkedHashMap<>();
            for (ContractMaster cm : allResults) {
                merged.put(cm.getInsuranceCompanyCode() + "|" + cm.getPolicyNumber(), new Dto0_ContractMaster(cm));
            }
            for (ContractMasterGa ga : gaResults) {
                String key = ga.getPartnerCompany() + "|" + ga.getPolicyNumber();
                merged.putIfAbsent(key, new Dto0_ContractMaster(ga));
            }
            // 4. DTO 레벨 필터: 원수사 미응답 건 제외
            // MegaNet은 contractStatusInsurer(계약상태_원수사)가 빈값이면 상세상태 무관하게 전부 제외
            List<Dto0_ContractMaster> dtoList = merged.values().stream()
                    .filter(dto -> {
                        String insurer = dto.getContractStatusInsurer() != null ? dto.getContractStatusInsurer().trim() : "";
                        return !insurer.isEmpty();
                    })
                    .collect(Collectors.toList());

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
     * 계약마스터_GA 목록 조회 - Response 반환
     */
    public ResponseContractMasterGaPage searchContractsGaResponse(
            String partnerCompany,
            String policyNumber,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String contractor,
            String insured,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String productCategory,
            String storeCode,
            String paymentMethod,
            String managementMode,
            boolean includeClosedDismissed,
            boolean simpleRegistrationOnly,
            String productName,
            String productCode,
            String contractorPhone,
            String birthDate,
            String recruitEmployeeName,
            String collectionEmployeeName,
            Pageable pageable) {

        ResponseContractMasterGaPage response = new ResponseContractMasterGaPage();
        try {
            long t0 = System.currentTimeMillis();
            if (!StringUtils.hasText(managementMode)) managementMode = "1";

            // 조직필터: BFS 하위 점포코드 + 최신 마감 월도 → DB 서브쿼리
            Set<String> orgStoreCodes = getOrgStoreCodes(storeCode);
            String latestMonth = closingDataCacheService.getLatestMonth();
            long t1 = System.currentTimeMillis();
            log.info("[PERF-GA-RESP] getOrgStoreCodes: {}ms, {}개 점포", t1 - t0,
                    orgStoreCodes != null ? orgStoreCodes.size() : 0);

            List<ContractMasterGa> allResults = contractMasterGaQueryRepository.search(
                    partnerCompany, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractor, insured,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productCategory,
                    paymentMethod, managementMode, orgStoreCodes, latestMonth, simpleRegistrationOnly,
                    productName, productCode, contractorPhone, birthDate,
                    recruitEmployeeName, collectionEmployeeName);

            long t2 = System.currentTimeMillis();
            log.info("[PERF-GA-RESP] QueryDSL searchAll: {}ms, {}건", t2 - t1, allResults.size());

            // DTO 변환
            List<Dto0_ContractMasterGa> dtoList = allResults.stream()
                    .map(Dto0_ContractMasterGa::new)
                    .collect(Collectors.toList());
            enrichDtoGaList(dtoList, contractDateFrom);

            long t3 = System.currentTimeMillis();
            log.info("[PERF-GA-RESP] DTO+enrich: {}ms, 총: {}ms", t3 - t2, t3 - t0);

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

    /**
     * 계약마스터 단건 조회 - Response 반환
     */
    public ResponseContractMaster findByContractIdResponse(String insuranceCompanyCode, String policyNumber) {
        ResponseContractMaster response = new ResponseContractMaster();
        try {
            ContractMaster.Id id = new ContractMaster.Id(insuranceCompanyCode, policyNumber);
            Optional<ContractMaster> optional = contractMasterQdslRepository.findById(id);
            if (optional.isPresent()) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new Dto0_ContractMaster(optional.get()));
            } else {
                response.setResult(false);
                response.setMessage("데이터를 찾을 수 없습니다.");
            }
        } catch (Exception e) {
            log.error("계약마스터 단건 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약 등록 - Response 반환
     */
    @Transactional
    public ResponseContractMaster registerContractResponse(ContractMaster contractMaster) {
        ResponseContractMaster response = new ResponseContractMaster();
        try {
            ContractMaster saved = contractMasterQdslRepository.save(contractMaster);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new Dto0_ContractMaster(saved));
        } catch (Exception e) {
            log.error("계약 등록 실패", e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약_GA 등록 - Response 반환
     */
    @Transactional
    public ResponseContractMasterGa registerContractGaResponse(ContractMasterGa contractMasterGa) {
        ResponseContractMasterGa response = new ResponseContractMasterGa();
        try {
            ContractMasterGa saved = contractMasterGaQueryRepository.save(contractMasterGa);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new Dto0_ContractMasterGa(saved));
        } catch (Exception e) {
            log.error("계약_GA 등록 실패", e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약상태이력 조회 - Response 반환
     */
    public ResponseContractStatusHistoryPage findStatusHistoriesResponse(String insuranceCompanyCode, String policyNumber) {
        ResponseContractStatusHistoryPage response = new ResponseContractStatusHistoryPage();
        try {
            List<ContractStatusHistory> histories = contractStatusHistoryQdslRepository
                    .search(insuranceCompanyCode, policyNumber);
            List<Dto0_ContractStatusHistory> dtoList = histories.stream()
                    .map(Dto0_ContractStatusHistory::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약상태이력 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }


    /**
     * 조직 필터용 하위 점포코드 조회 (BFS) — ClosingDataCacheService 인메모리 캐시.
     * @return null=조직필터 없음(전체), non-empty=하위 점포코드 Set
     */
    Set<String> getOrgStoreCodes(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return null;
        Set<String> storeCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
        return storeCodes.isEmpty() ? null : storeCodes;
    }

    /**
     * Dto0_ContractMaster 리스트에 사원명, 보험사명, 조직계층을 일괄 설정 (JOIN-like enrichment)
     */
    private void enrichDtoList(List<Dto0_ContractMaster> dtoList, String contractDateFrom, boolean useRecruitForOrg) {
        if (dtoList == null || dtoList.isEmpty()) return;
        long enrichT0 = System.currentTimeMillis();

        // 사원명 + 조직계층: ClosingDataCacheService 인메���리 캐시 사용 (DB 조회 제거)
        Map<String, String> insuranceNameMap = insuranceNameCache;

        // ��산P 복원: convertedP1stYear=0(또는 null)인 건 → 계약상태이력에서 최초 정상 이력의 환산P 사용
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

    /**
     * Dto0_ContractMasterGa 리스트에 사원명, 보험사명, 조직계층을 일괄 설정
     */
    private void enrichDtoGaList(List<Dto0_ContractMasterGa> dtoList, String contractDateFrom) {
        if (dtoList == null || dtoList.isEmpty()) return;

        Map<String, String> insuranceNameMap = insuranceNameCache;

        // DTO enrichment — 사원명/조직계층은 인메모리 캐시 사용
        for (Dto0_ContractMasterGa dto : dtoList) {
            String recruitName = closingDataCacheService.getEmployeeName(dto.getRecruitEmployeeCode());
            String collectionName = closingDataCacheService.getEmployeeName(dto.getCollectionEmployeeCode());
            dto.setRecruitEmployeeName(recruitName != null ? recruitName : "");
            dto.setCollectionEmployeeName(collectionName != null ? collectionName : "");

            // GA의 partnerCompany는 보험사코드
            dto.setInsuranceCompanyName(getInsuranceCompanyName(insuranceNameMap, dto.getPartnerCompany()));

            // 조직계층 enrichment (모집사원 기준)
            SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(dto.getRecruitEmployeeCode());
            if (ce != null) {
                dto.setBusinessUnitName(ce.getBusinessUnitName());
                dto.setHeadquartersName(ce.getHeadquartersName());
                dto.setSubBranchName(ce.getSubBranchName());
                dto.setCenterName(ce.getName());
                dto.setTeamName(ce.getTeamName());
            }
        }
    }

    // ========== 보험사명 조회 공통 ==========

    /**
     * 0 또는 null 체크 (유지율 모집고/유지고 전부 0인 행 제거용)
     */
    private static boolean isZeroOrNull(Double v) {
        return v == null || v == 0.0;
    }

    /**
     * searchCriteria(조회기준)에 따라 요약행/FP행 필터링.
     * SP @조회화면구분: 사업단별→요약만, 본부별→요약+본부까지, 지점별→전부, FP별→전부(기본)
     */
    private List<Dto0_RetentionRate> filterBySearchCriteria(List<Dto0_RetentionRate> allRows, String searchCriteria) {
        if (!StringUtils.hasText(searchCriteria) || "FP별".equals(searchCriteria)) {
            return allRows; // 기본: 요약행 + 개인FP 전부
        }
        int maxSortOrder4;
        boolean includeFP;
        switch (searchCriteria) {
            case "사업단별":
                maxSortOrder4 = 1; includeFP = false; break;
            case "본부별":
                maxSortOrder4 = 2; includeFP = false; break;
            case "지점별":
                maxSortOrder4 = 3; includeFP = false; break;
            default:
                return allRows;
        }
        final int max = maxSortOrder4;
        return allRows.stream()
                .filter(d -> {
                    Integer so4 = d.getSortOrder4();
                    if (so4 != null && so4 <= max) return true; // 요약행
                    if (includeFP && so4 == null) return true;   // 개인FP
                    return false;
                })
                .collect(Collectors.toList());
    }

    /**
     * SP P_계약_유지율_01_조회 기준: 요약행 4단계 생성 + 낙폭차 계산
     * 순서4=0: 전체합계, 1: 사업단합계, 2: 본부합계, 3: 지점합계
     */
    private List<Dto0_RetentionRate> buildRetentionRateSummaryRows(
            List<Dto0_RetentionRate> fpList, String calculationMonth) {

        List<Dto0_RetentionRate> summaries = new ArrayList<>();

        // 전체합계 (순서4=0)
        Dto0_RetentionRate total = aggregateGroup(fpList, "", "회사전체", "", "", "", "전체합계", 1, 0);
        if (total != null) summaries.add(total);

        // 사업단합계 (순서4=1): GROUP BY 사업단코드
        Map<String, List<Dto0_RetentionRate>> byBu = fpList.stream()
                .filter(d -> d.getBusinessUnitCode() != null)
                .collect(Collectors.groupingBy(d -> nvl(d.getBusinessUnitCode())));
        for (var entry : byBu.entrySet()) {
            String buName = entry.getValue().stream().map(Dto0_RetentionRate::getBusinessUnitName)
                    .filter(n -> n != null && !n.isEmpty()).findFirst().orElse("");
            Dto0_RetentionRate buRow = aggregateGroup(entry.getValue(),
                    entry.getKey(), buName, "", "", "", "사업단합계", 1, 1);
            if (buRow != null) summaries.add(buRow);
        }

        // 본부합계 (순서4=2): GROUP BY 사업단+본부
        Map<String, List<Dto0_RetentionRate>> byHq = fpList.stream()
                .filter(d -> d.getHeadquartersCode() != null)
                .collect(Collectors.groupingBy(d -> nvl(d.getBusinessUnitCode()) + "|" + nvl(d.getHeadquartersCode())));
        for (var entry : byHq.entrySet()) {
            List<Dto0_RetentionRate> group = entry.getValue();
            String buName = group.stream().map(Dto0_RetentionRate::getBusinessUnitName)
                    .filter(n -> n != null && !n.isEmpty()).findFirst().orElse("");
            String hqName = group.stream().map(Dto0_RetentionRate::getHeadquartersName)
                    .filter(n -> n != null && !n.isEmpty()).findFirst().orElse("");
            String[] keys = entry.getKey().split("\\|", -1);
            Dto0_RetentionRate hqRow = aggregateGroup(group,
                    keys[0], buName, keys[1], hqName, "", "본부합계", 1, 2);
            if (hqRow != null) summaries.add(hqRow);
        }

        // 지점합계 (순서4=3): GROUP BY 사업단+본부+지점
        Map<String, List<Dto0_RetentionRate>> byBr = fpList.stream()
                .filter(d -> d.getSubBranchCode() != null)
                .collect(Collectors.groupingBy(d -> nvl(d.getBusinessUnitCode()) + "|" + nvl(d.getHeadquartersCode()) + "|" + nvl(d.getSubBranchCode())));
        for (var entry : byBr.entrySet()) {
            List<Dto0_RetentionRate> group = entry.getValue();
            String buName = group.stream().map(Dto0_RetentionRate::getBusinessUnitName)
                    .filter(n -> n != null && !n.isEmpty()).findFirst().orElse("");
            String hqName = group.stream().map(Dto0_RetentionRate::getHeadquartersName)
                    .filter(n -> n != null && !n.isEmpty()).findFirst().orElse("");
            String brName = group.stream().map(Dto0_RetentionRate::getSubBranchName)
                    .filter(n -> n != null && !n.isEmpty()).findFirst().orElse("");
            String[] keys = entry.getKey().split("\\|", -1);
            Dto0_RetentionRate brRow = aggregateGroup(group,
                    keys[0], buName, keys.length > 1 ? keys[1] : "", hqName, brName, "지점합계", 1, 3);
            if (brRow != null) summaries.add(brRow);
        }

        // 낙폭차 계산: 전월 데이터와 비교 (전체합계에만 적용, SP 기준)
        if (total != null) {
            try {
                String prevMonth = calcPrevMonth(calculationMonth);
                Map<String, List<ContractMaintenanceRate03InsuranceCompanyBy>> prevCache = getRetentionRate03Cache(prevMonth);
                // 전월 전체 합산
                List<ContractMaintenanceRate03InsuranceCompanyBy> allPrev = new ArrayList<>();
                for (List<ContractMaintenanceRate03InsuranceCompanyBy> v : prevCache.values()) {
                    allPrev.addAll(v);
                }
                double prevSum13Recruit = allPrev.stream().mapToDouble(r -> r.getCol13() != null ? r.getCol13() : 0).sum();
                double prevSum13Maint = allPrev.stream().mapToDouble(r -> r.getCol13_Maintenance() != null ? r.getCol13_Maintenance() : 0).sum();
                double prevRate13 = calcRate(prevSum13Maint, prevSum13Recruit);

                double prevSum18Recruit = allPrev.stream().mapToDouble(r -> r.getCol18() != null ? r.getCol18() : 0).sum();
                double prevSum18Maint = allPrev.stream().mapToDouble(r -> r.getCol18_Maintenance() != null ? r.getCol18_Maintenance() : 0).sum();
                double prevRate18 = calcRate(prevSum18Maint, prevSum18Recruit);

                double prevSum24Recruit = allPrev.stream().mapToDouble(r -> r.getCol24() != null ? r.getCol24() : 0).sum();
                double prevSum24Maint = allPrev.stream().mapToDouble(r -> r.getCol24_Maintenance() != null ? r.getCol24_Maintenance() : 0).sum();
                double prevRate24 = calcRate(prevSum24Maint, prevSum24Recruit);

                total.setDropRate13_14(total.getCol14_MaintenanceRate() != null ? truncate1(total.getCol14_MaintenanceRate() - prevRate13) : 0.0);
                total.setDropRate18_19(total.getCol19_MaintenanceRate() != null ? truncate1(total.getCol19_MaintenanceRate() - prevRate18) : 0.0);
                total.setDropRate24_25(total.getCol25_MaintenanceRate() != null ? truncate1(total.getCol25_MaintenanceRate() - prevRate24) : 0.0);
            } catch (Exception e) {
                log.warn("낙폭차 계산 실패 (전월 데이터 없음): {}", e.getMessage());
            }
        }

        return summaries;
    }

    /** 그룹 집계 → 요약 DTO 생성. SP 유지율 공식: ROUND(((SUM(유지고)/1000) / (SUM(모집고)/1000)) * 100, 1, 1) */
    private Dto0_RetentionRate aggregateGroup(List<Dto0_RetentionRate> group,
            String buCode, String buName, String hqCode, String hqName, String brName,
            String positionLabel, int sortOrder3, int sortOrder4) {
        if (group == null || group.isEmpty()) return null;

        Dto0_RetentionRate r = new Dto0_RetentionRate((ContractMaintenanceRate03InsuranceCompanyBy) null);
        r.setBusinessUnitCode(buCode);
        r.setBusinessUnitName(buName);
        r.setHeadquartersCode(hqCode);
        r.setHeadquartersName(hqName);
        r.setSubBranchName(brName);
        r.setPositionName(positionLabel);
        r.setSortOrder3(sortOrder3);
        r.setSortOrder4(sortOrder4);
        r.setRecruitEmployeeCode("");
        r.setRecruitEmployeeName("");

        // 각 회차별 SUM
        double s2r = 0, s2m = 0, s4r = 0, s4m = 0, s7r = 0, s7m = 0;
        double s13r = 0, s13m = 0, s14r = 0, s14m = 0, s18r = 0, s18m = 0;
        double s19r = 0, s19m = 0, s24r = 0, s24m = 0, s25r = 0, s25m = 0;
        double s26r = 0, s26m = 0, s213r = 0, s213m = 0, s219r = 0, s219m = 0, s225r = 0, s225m = 0;

        for (Dto0_RetentionRate d : group) {
            s2r += d.getCol2() != null ? d.getCol2() : 0;
            s2m += d.getCol2_Maintenance() != null ? d.getCol2_Maintenance() : 0;
            s4r += d.getCol4() != null ? d.getCol4() : 0;
            s4m += d.getCol4_Maintenance() != null ? d.getCol4_Maintenance() : 0;
            s7r += d.getCol7() != null ? d.getCol7() : 0;
            s7m += d.getCol7_Maintenance() != null ? d.getCol7_Maintenance() : 0;
            s13r += d.getCol13() != null ? d.getCol13() : 0;
            s13m += d.getCol13_Maintenance() != null ? d.getCol13_Maintenance() : 0;
            s14r += d.getCol14() != null ? d.getCol14() : 0;
            s14m += d.getCol14_Maintenance() != null ? d.getCol14_Maintenance() : 0;
            s18r += d.getCol18() != null ? d.getCol18() : 0;
            s18m += d.getCol18_Maintenance() != null ? d.getCol18_Maintenance() : 0;
            s19r += d.getCol19() != null ? d.getCol19() : 0;
            s19m += d.getCol19_Maintenance() != null ? d.getCol19_Maintenance() : 0;
            s24r += d.getCol24() != null ? d.getCol24() : 0;
            s24m += d.getCol24_Maintenance() != null ? d.getCol24_Maintenance() : 0;
            s25r += d.getCol25() != null ? d.getCol25() : 0;
            s25m += d.getCol25_Maintenance() != null ? d.getCol25_Maintenance() : 0;
            s26r += d.getCol2_6() != null ? d.getCol2_6() : 0;
            s26m += d.getCol2_6_Maintenance() != null ? d.getCol2_6_Maintenance() : 0;
            s213r += d.getCol2_13() != null ? d.getCol2_13() : 0;
            s213m += d.getCol2_13_Maintenance() != null ? d.getCol2_13_Maintenance() : 0;
            s219r += d.getCol2_19() != null ? d.getCol2_19() : 0;
            s219m += d.getCol2_19_Maintenance() != null ? d.getCol2_19_Maintenance() : 0;
            s225r += d.getCol2_25() != null ? d.getCol2_25() : 0;
            s225m += d.getCol2_25_Maintenance() != null ? d.getCol2_25_Maintenance() : 0;
        }

        r.setCol2(s2r); r.setCol2_Maintenance(s2m); r.setCol2_MaintenanceRate(calcRate(s2m, s2r));
        r.setCol4(s4r); r.setCol4_Maintenance(s4m); r.setCol4_MaintenanceRate(calcRate(s4m, s4r));
        r.setCol7(s7r); r.setCol7_Maintenance(s7m); r.setCol7_MaintenanceRate(calcRate(s7m, s7r));
        r.setCol13(s13r); r.setCol13_Maintenance(s13m); r.setCol13_MaintenanceRate(calcRate(s13m, s13r));
        r.setCol14(s14r); r.setCol14_Maintenance(s14m); r.setCol14_MaintenanceRate(calcRate(s14m, s14r));
        r.setCol18(s18r); r.setCol18_Maintenance(s18m); r.setCol18_MaintenanceRate(calcRate(s18m, s18r));
        r.setCol19(s19r); r.setCol19_Maintenance(s19m); r.setCol19_MaintenanceRate(calcRate(s19m, s19r));
        r.setCol24(s24r); r.setCol24_Maintenance(s24m); r.setCol24_MaintenanceRate(calcRate(s24m, s24r));
        r.setCol25(s25r); r.setCol25_Maintenance(s25m); r.setCol25_MaintenanceRate(calcRate(s25m, s25r));
        r.setCol2_6(s26r); r.setCol2_6_Maintenance(s26m); r.setCol2_6_MaintenanceRate(calcRate(s26m, s26r));
        r.setCol2_13(s213r); r.setCol2_13_Maintenance(s213m); r.setCol2_13_MaintenanceRate(calcRate(s213m, s213r));
        r.setCol2_19(s219r); r.setCol2_19_Maintenance(s219m); r.setCol2_19_MaintenanceRate(calcRate(s219m, s219r));
        r.setCol2_25(s225r); r.setCol2_25_Maintenance(s225m); r.setCol2_25_MaintenanceRate(calcRate(s225m, s225r));

        return r;
    }

    /** SP ROUND(((유지고/1000) / (모집고/1000)) * 100, 1, 1) — truncate 모드 */
    private static double calcRate(double maintenance, double recruit) {
        if (recruit == 0 || maintenance == 0) return 0.0;
        return truncate1(((maintenance / 1000.0) / (recruit / 1000.0)) * 100.0);
    }

    /** MSSQL ROUND(x, 1, 1) = truncate to 1 decimal place */
    private static double truncate1(double v) {
        return Math.floor(v * 10.0) / 10.0;
    }

    private static String nvl(String s) { return s != null ? s : ""; }

    /** 전월 월도 계산: YYYYMM → 전월 YYYYMM */
    private static String calcPrevMonth(String yyyymm) {
        int year = Integer.parseInt(yyyymm.substring(0, 4));
        int month = Integer.parseInt(yyyymm.substring(4, 6));
        month--;
        if (month == 0) { month = 12; year--; }
        return String.format("%04d%02d", year, month);
    }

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
        // 최신 명칭 오버라이드 (DB에 구 명칭이 남아있는 경우 대응)
        map.putAll(InsuranceConstants.INSURANCE_COMPANY_NAME_MAP);
        return map;
    }

    private Map<String, String> loadContractStatusNameMap() {
        Map<String, String> map = new HashMap<>();
        map.put("C01", "정상");
        map.put("C02", "납입중지");
        map.put("C03", "유예");
        map.put("C04", "면제");
        map.put("C05", "부활");
        map.put("C06", "만기");
        map.put("C07", "소멸");
        map.put("C08", "해약");
        map.put("C09", "실효");
        map.put("C10", "취소");
        map.put("C11", "철회");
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

    // ========== 1. 쉐어목록 조회 (계약등록 사업단 - 상세 내 쉐어탭) ==========

    public ResponseCommissionShareHolderPage searchSharesByContractCodeResponse(Integer contractCode) {
        ResponseCommissionShareHolderPage response = new ResponseCommissionShareHolderPage();
        try {
            List<CommissionShareHolder> shares = commissionShareHolderQdslRepository.search(contractCode);
            List<Dto1_CommissionShareHolder> dtoList = shares.stream()
                    .map(Dto1_CommissionShareHolder::new)
                    .collect(Collectors.toList());

            // enrichment: 사원명, 보험사명
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = new HashSet<>();
            for (Dto1_CommissionShareHolder dto : dtoList) {
                if (dto.getEmployeeCode() != null) empCodes.add(dto.getEmployeeCode());
            }
            Map<String, String> empNameMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> empCodeList = new ArrayList<>(empCodes);
                for (int i = 0; i < empCodeList.size(); i += 2000) {
                    List<String> chunk = empCodeList.subList(i, Math.min(i + 2000, empCodeList.size()));
                    employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e ->
                            empNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
                }
            }
            for (Dto1_CommissionShareHolder dto : dtoList) {
                dto.setEmployeeName(empNameMap.getOrDefault(dto.getEmployeeCode(), ""));
                dto.setInsuranceCompanyName(getInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("쉐어목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    // ========== 2. 납입이력 조회 (계약등록 사업단 - 상세 내 납입탭) ==========

    public ResponsePaymentHistoryPage searchPaymentHistoryResponse(String insuranceCompanyCode, String policyNumber) {
        ResponsePaymentHistoryPage response = new ResponsePaymentHistoryPage();
        try {
            List<CollectionInfo> list = collectionInfoQdslRepository.search(
                    insuranceCompanyCode, policyNumber);

            List<Dto0_PaymentHistory> dtoList = list.stream()
                    .map(Dto0_PaymentHistory::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("납입이력 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    // ========== 3. 쉐어현황 (사업단 메뉴) ==========

    public ResponseCommissionShareHolderPage searchShareStatusResponse(String storeCode, String employeeCode) {
        ResponseCommissionShareHolderPage response = new ResponseCommissionShareHolderPage();
        try {
            long t0 = System.currentTimeMillis();

            // 조직필터: BFS 하위 점포코드 + 최신 마감 월도 → DB 서브쿼리
            final Set<String> orgStoreCodes;
            final String latestMonth = closingDataCacheService.getLatestMonth();
            if (!StringUtils.hasText(employeeCode) && StringUtils.hasText(storeCode)) {
                Set<String> storeCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
                orgStoreCodes = storeCodes.isEmpty() ? null : storeCodes;
            } else {
                orgStoreCodes = null;
            }

            // QueryDSL 조회 (서브쿼리 방식)
            List<CommissionShareHolder> shares = commissionShareHolderQdslRepository.searchAll(
                    employeeCode, orgStoreCodes, latestMonth);
            long t3 = System.currentTimeMillis();
            log.info("[PERF-SHARE] QueryDSL searchAll: {}ms, {}건", t3 - t0, shares.size());

            long t4 = System.currentTimeMillis();
            List<Dto1_CommissionShareHolder> dtoList = shares.stream()
                    .map(Dto1_CommissionShareHolder::new)
                    .collect(Collectors.toList());

            // enrichment
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = new HashSet<>();
            for (Dto1_CommissionShareHolder dto : dtoList) {
                if (dto.getEmployeeCode() != null) empCodes.add(dto.getEmployeeCode());
                if (dto.getRegistrar() != null) empCodes.add(dto.getRegistrar());
            }
            Map<String, String> empNameMap = new HashMap<>();
            Map<String, String> empDirectStoreMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> codeList = new ArrayList<>(empCodes);
                int chunkSize = 2000;
                for (int i = 0; i < codeList.size(); i += chunkSize) {
                    List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                    employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e -> {
                        empNameMap.put(e.getEmployeeCode(), e.getEmployeeName());
                        if (e.getDirectStore() != null && !e.getDirectStore().isBlank()) {
                            empDirectStoreMap.put(e.getEmployeeCode(), e.getDirectStore());
                        } else if (e.getStoreCode() != null && !e.getStoreCode().isBlank()) {
                            empDirectStoreMap.put(e.getEmployeeCode(), e.getStoreCode());
                        }
                    });
                }
            }
            // 점포코드 → 점포명 매핑
            Set<String> storeCodesForName = new HashSet<>(empDirectStoreMap.values());
            Map<String, String> storeNameMap = new HashMap<>();
            if (!storeCodesForName.isEmpty()) {
                storeMasterRepository.findAllById(storeCodesForName).forEach(s ->
                        storeNameMap.put(s.getStoreCode(), s.getStoreName()));
            }
            for (Dto1_CommissionShareHolder dto : dtoList) {
                dto.setEmployeeName(empNameMap.getOrDefault(dto.getEmployeeCode(), ""));
                dto.setInsuranceCompanyName(getInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));
                // 조직계층 (마감 사원마스터 캐시)
                SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(dto.getEmployeeCode());
                if (ce != null) {
                    dto.setBusinessUnitName(ce.getBusinessUnitName());
                    dto.setHeadquartersName(ce.getHeadquartersName());
                    dto.setSubBranchName(ce.getSubBranchName());
                    dto.setCenterName(ce.getName());
                    dto.setTeamName(ce.getTeamName());
                } else {
                    String directStore = empDirectStoreMap.get(dto.getEmployeeCode());
                    if (directStore != null) {
                        dto.setBusinessUnitName(storeNameMap.getOrDefault(directStore, ""));
                    }
                }
            }
            long t5 = System.currentTimeMillis();
            log.info("[PERF-SHARE] enrichment: {}ms", t5 - t4);
            log.info("[PERF-SHARE] 전체: {}ms, {}건", t5 - t0, dtoList.size());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("쉐어현황 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    // ========== 4. 미유지(연체/실효) ==========

    public ResponseOverdueLapsedPage searchOverdueLapsedResponse(
            String storeCode, String insuranceTypeCode, String insuranceCompanyCode, String collectionStatus,
            String employeeCode, String policyNumber,
            String contractMonthFrom, String contractMonthTo,
            String lastPaymentMonthFrom, String lastPaymentMonthTo,
            String contractorName, String insuredName,
            String productCategory, String installmentFrom, String installmentTo) {

        ResponseOverdueLapsedPage response = new ResponseOverdueLapsedPage();
        try {
            // ─── MegaNet 저장 프로시저 P_OverdueORLapsedContract_미유지_연체실효 분석 결과 ───
            // 실제 사용하는 파라미터:
            //   @점포코드 → storeCode (F_ORG_TopDown JOIN)
            //   @보험사코드 → insuranceCompanyCode (LIKE 매칭)
            //   @수납상태 → collectionStatus (VIEW 계산값 필터)
            //   @사원코드 → employeeCode (수금사원코드 필터)
            //   @최종납입월도시작/종료 → lastPaymentMonthFrom/To (최종납입월도 BETWEEN 필터, DB 적용됨)
            //   @계약년월시작/종료 → contractMonthFrom/To (계약일자 BETWEEN 필터, DB 적용됨)
            //   @계약자명, @피보험자명 → LIKE 필터
            // SP에서 주석처리된 파라미터 (미사용):
            //   @시작회차/종료회차 → 미사용 (SP line 115 주석처리)
            //   @상품종류 → 미사용 (SP line 124 주석처리)
            //   @기준년월, @증권번호 → 미사용
            // collectionStatus = 연체/실효 → VIEW(계약마스터_통계_미유지V)가 getdate() 기준 계산

            // 조직필터: BFS 하위 점포코드 + 최신 마감 월도 → DB 서브쿼리
            Set<String> orgStoreCodes = getOrgStoreCodes(storeCode);
            String latestMonth = closingDataCacheService.getLatestMonth();

            // 수납상태 필터용 기준월도: 현재 월도 (MegaNet은 getdate() 기준 연체/실효 판정)
            java.time.LocalDate now = java.time.LocalDate.now();
            String referenceMonth = String.format("%d%02d", now.getYear(), now.getMonthValue());

            // 미유지: 수금사원코드만 사용 (모집사원코드 미사용) → managementMode="1"
            List<ContractMaster> results = contractMasterQdslRepository.searchOverdueLapsed(
                    insuranceCompanyCode, insuranceTypeCode,
                    policyNumber, contractMonthFrom, contractMonthTo,
                    lastPaymentMonthFrom, lastPaymentMonthTo,
                    contractorName, insuredName, employeeCode,
                    orgStoreCodes, latestMonth);

            // 수납상태 계산 + 필터 (MegaNet 계약마스터_통계_미유지V VIEW 로직)
            // computeCollectionStatus() 내부에서 VIEW의 모든 조건 체크:
            //   계약상태=C01, 계약구분 NOT IN (자동차,일반), 납입주기=월납,
            //   계약상세상태 제외 목록, ISDATE 체크, 농협 특별 규칙 등
            // 빈 문자열 반환 시 = VIEW 조건 미충족 → 제외
            final String refMonth = referenceMonth;
            List<Dto0_OverdueLapsed> dtoList = results.stream()
                    .map(c -> {
                        Dto0_OverdueLapsed dto = new Dto0_OverdueLapsed(c);
                        dto.setCollectionStatus(computeCollectionStatus(c, refMonth));
                        return dto;
                    })
                    .filter(dto -> StringUtils.hasText(dto.getCollectionStatus()))
                    .filter(dto -> !StringUtils.hasText(collectionStatus) || collectionStatus.equals(dto.getCollectionStatus()))
                    .collect(Collectors.toList());

            // enrichment
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = new HashSet<>();
            for (Dto0_OverdueLapsed dto : dtoList) {
                if (dto.getCollectionEmployeeCode() != null) empCodes.add(dto.getCollectionEmployeeCode());
            }
            // Employee 테이블에서 사원명 + directStore 동시 조회
            Map<String, String> empNameMap = new HashMap<>();
            Map<String, String> empDirectStoreMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> empCodeList = new ArrayList<>(empCodes);
                for (int i = 0; i < empCodeList.size(); i += 2000) {
                    List<String> chunk = empCodeList.subList(i, Math.min(i + 2000, empCodeList.size()));
                    employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e -> {
                        empNameMap.put(e.getEmployeeCode(), e.getEmployeeName());
                        empDirectStoreMap.put(e.getEmployeeCode(), e.getDirectStore());
                    });
                }
            }

            // 계약상태명 매핑 (MegaNet 표준 코드)
            Map<String, String> statusNameMap = loadContractStatusNameMap();

            // 조직계층 enrichment — 최신 마감 스냅샷 인메모리 캐시 사용 (DB 조회 불필요)
            for (Dto0_OverdueLapsed dto : dtoList) {
                dto.setCollectionEmployeeName(empNameMap.getOrDefault(dto.getCollectionEmployeeCode(), ""));
                dto.setInsuranceCompanyName(getInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));
                dto.setContractStatusName(statusNameMap.getOrDefault(dto.getContractStatus(), dto.getContractStatus()));

                SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(dto.getCollectionEmployeeCode());
                if (ce != null) {
                    dto.setCollectionDirectStoreCode(ce.getDirectStoreCode());
                    dto.setBusinessUnitName(ce.getBusinessUnitName());
                    dto.setHeadquartersName(ce.getHeadquartersName());
                    dto.setSubBranchName(ce.getSubBranchName());
                    dto.setCenterName(ce.getName());
                    dto.setTeamName(ce.getTeamName());
                } else {
                    String directStore = empDirectStoreMap.get(dto.getCollectionEmployeeCode());
                    if (StringUtils.hasText(directStore)) {
                        dto.setCollectionDirectStoreCode(directStore);
                    }
                }
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("미유지(연체/실효) 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 수납상태 계산 — MegaNet 계약마스터_통계_미유지V VIEW 로직 정밀 재현
     * <p>
     * MegaNet VIEW 조건:
     * 계약상태 = 'C01', 계약구분 NOT IN ('자동차','일반'), 납입주기 = '월납',
     * ISDATE(최종납입월도+'01')=1, 계약일자 비어있지 않음,
     * 계약상세상태 NOT IN ('05','07','08','09','10','11','14','16','17','18','19','20','21','22')
     * <p>
     * 수납상태 계산 (datediff month 기준):
     * ISR116/ISR212(농협): gap=3→연체, gap=4→실효예정, gap>4→실효
     * 기타 보험사:        gap=2→연체, gap=3→실효예정, gap>3→실효
     * 그 외: 정상
     * <p>
     * 계약상태가 C01 아닌 경우: 계약상태명 표시 (C07→실효 등)
     */
    private String computeCollectionStatus(ContractMaster c, String referenceMonth) {
        String contractStatus = c.getContractStatus();
        String insuranceCompanyCode = c.getInsuranceCompanyCode();

        // VIEW 조건: 계약상태 = C01 일 때만 연체/실효예정/실효 계산
        if (!"C01".equals(contractStatus)) {
            // C07 등 실효 상태 → 계약상태명 반환 (stored procedure에서 WHERE 수납상태='실효' 매칭용)
            if ("C07".equals(contractStatus) || "C06".equals(contractStatus) || "C08".equals(contractStatus)) {
                return "실효";
            }
            if ("".equals(contractStatus) || contractStatus == null) {
                return ""; // 계약상태 미설정 → 미유지 대상 아님
            }
            return ""; // 계약상태명은 별도 매핑
        }

        // VIEW 추가 조건 체크 (이 조건을 통과하지 못하면 계약상태명 반환)
        String contractType = c.getContractType();
        if ("자동차".equals(contractType) || "일반".equals(contractType)) {
            return ""; // VIEW에서 계약상태명 반환 경로
        }
        String paymentCycle = c.getPaymentCycle();
        if (!"월납".equals(paymentCycle)) {
            return "";
        }
        String lpm = c.getLastPaymentMonth();
        if (!StringUtils.hasText(lpm)) {
            // 최종납입월도 없으면 계약일자 기준 계산
            String contractDate = c.getContractDate();
            if (!StringUtils.hasText(contractDate) || contractDate.length() < 6) return "";
            lpm = contractDate.substring(0, 6);
        } else {
            lpm = lpm.replace("-", "");
            if (lpm.length() >= 6) lpm = lpm.substring(0, 6);
            // ISDATE 체크: 유효한 YYYYMM인지
            try {
                int m = Integer.parseInt(lpm.substring(4, 6));
                if (m < 1 || m > 12) return "";
            } catch (NumberFormatException e) {
                return "";
            }
        }
        String contractDate = c.getContractDate();
        if (!StringUtils.hasText(contractDate) || "".equals(contractDate.trim())) {
            return "";
        }
        // 계약상세상태 제외 목록
        String cds = c.getContractDetailStatus();
        if (cds != null) {
            switch (cds) {
                case "05":
                case "07":
                case "08":
                case "09":
                case "10":
                case "11":
                case "14":
                case "16":
                case "17":
                case "18":
                case "19":
                case "20":
                case "21":
                case "22":
                    return "";
            }
        }

        // gap 계산 (datediff month)
        try {
            int refYear = Integer.parseInt(referenceMonth.substring(0, 4));
            int refMon = Integer.parseInt(referenceMonth.substring(4, 6));
            int lpmYear = Integer.parseInt(lpm.substring(0, 4));
            int lpmMon = Integer.parseInt(lpm.substring(4, 6));
            int gap = (refYear * 12 + refMon) - (lpmYear * 12 + lpmMon);

            // ISR116(NH생명), ISR212(농협손보) → 연체 기준 gap=3
            boolean isNonghyup = "ISR116".equals(insuranceCompanyCode) || "ISR212".equals(insuranceCompanyCode);
            int overdueGap = isNonghyup ? 3 : 2;

            if (gap == overdueGap) {
                return "연체";
            } else if (gap == overdueGap + 1) {
                return "실효예정";
            } else if (gap > overdueGap + 1) {
                return "실효";
            } else {
                return ""; // gap < overdueGap → 정상 납입 → 미유지 대상 아님 (VIEW 제외)
            }
        } catch (NumberFormatException e) {
            return "";
        }
    }

    // ========== 5. 보험상품비교 확인서출력 ==========

    public ResponseInsuranceComparisonPage searchInsuranceComparisonResponse(
            String startDate, String endDate, String insuranceCompanyCode,
            String contractorName, String productName,
            String storeCode, String employeeCode) {

        ResponseInsuranceComparisonPage response = new ResponseInsuranceComparisonPage();
        try {
            // 조직필터: BFS 하위 점포코드 + 최신 마감 월도 → DB 서브쿼리
            Set<String> orgStoreCodes = null;
            String latestMonth = closingDataCacheService.getLatestMonth();
            if (StringUtils.hasText(storeCode) && !StringUtils.hasText(employeeCode)) {
                orgStoreCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
                if (orgStoreCodes.isEmpty()) orgStoreCodes = null;
            }

            // QueryDSL 조회 (서브쿼리 방식)
            List<InsuranceProductBGSNameHOSMR> results = insuranceProductComparisonQdslRepository.searchAll(
                    startDate, endDate, insuranceCompanyCode,
                    contractorName, productName, employeeCode, orgStoreCodes, latestMonth);

            List<Dto2_InsuranceComparison> dtoList = results.stream()
                    .map(Dto2_InsuranceComparison::new)
                    .collect(Collectors.toList());

            // enrichment — 인메모리 캐시 사용 (DB 조회 제거)
            Map<String, String> insuranceNameMap = insuranceNameCache;

            for (Dto2_InsuranceComparison dto : dtoList) {
                String empName = closingDataCacheService.getEmployeeName(dto.getEmployeeCode());
                String regName = closingDataCacheService.getEmployeeName(dto.getRegisterEmployeeCode());
                dto.setEmployeeName(empName != null ? empName : "");
                dto.setRegisterEmployeeName(regName != null ? regName : "");
                dto.setInsuranceCompanyName(getInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));

                SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(dto.getEmployeeCode());
                if (ce != null) {
                    dto.setBusinessUnitName(ce.getBusinessUnitName());
                    dto.setHeadquartersName(ce.getHeadquartersName());
                    dto.setSubBranchName(ce.getSubBranchName());
                    dto.setCenterName(ce.getName());
                    dto.setTeamName(ce.getTeamName());
                }
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("보험상품비교 확인서 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    // ========== 6. 수금이관 조회 ==========

    public ResponseCollectionTransferPage searchCollectionTransferResponse(
            String storeCode, String transferDateFrom, String transferDateTo,
            String sentEmployeeCode, String receivedEmployeeCode,
            String transferType, String transferReason, String orgCriteria) {

        ResponseCollectionTransferPage response = new ResponseCollectionTransferPage();
        try {
            // transferType(A/B)는 테이블 선택용(본사/사업단)이므로 Category 컬럼 필터에 사용하지 않음
            // TODO: 수금이관이력 테이블의 사원코드(000045 형식)가 Employee 테이블(M430045 형식)과 다름
            // MegaNet SP 내부 매핑 로직 파악 후 조직필터 적용 필요
            List<ContractMasterCollectionTransferHistory> results = collectionTransferHistoryQdslRepository.searchAll(
                    transferDateFrom, transferDateTo, transferReason, sentEmployeeCode, receivedEmployeeCode);
            List<Dto3_CollectionTransfer> dtoList = results.stream()
                    .map(Dto3_CollectionTransfer::new)
                    .collect(Collectors.toList());

            // enrichment: 계약정보 배치 JOIN (N+1 방지)
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = new HashSet<>();
            Map<String, ContractMaster> contractMap = new HashMap<>();

            // 1. 사원코드 수집 + 유니크 (보험사코드, 증권번호) 쌍 수집
            Set<String> uniqueIsrCodes = new HashSet<>();
            Map<String, Set<String>> isrToPolicies = new HashMap<>();
            for (Dto3_CollectionTransfer dto : dtoList) {
                if (dto.getPreviousCollectionEmployeeCode() != null)
                    empCodes.add(dto.getPreviousCollectionEmployeeCode());
                if (dto.getCurrentCollectionEmployeeCode() != null)
                    empCodes.add(dto.getCurrentCollectionEmployeeCode());
                if (dto.getInsuranceCompanyCode() != null && dto.getPolicyNumber() != null) {
                    isrToPolicies.computeIfAbsent(dto.getInsuranceCompanyCode(), k -> new HashSet<>())
                            .add(dto.getPolicyNumber());
                }
            }

            // 2. 보험사별 배치 조회 (2000건씩 청크)
            for (Map.Entry<String, Set<String>> entry : isrToPolicies.entrySet()) {
                String isrCode = entry.getKey();
                List<String> policyList = new ArrayList<>(entry.getValue());
                for (int i = 0; i < policyList.size(); i += 2000) {
                    List<String> chunk = policyList.subList(i, Math.min(i + 2000, policyList.size()));
                    contractMasterQdslRepository.findByInsuranceCompanyCodeAndPolicyNumberIn(isrCode, chunk)
                            .forEach(cm -> contractMap.put(cm.getInsuranceCompanyCode() + "|" + cm.getPolicyNumber(), cm));
                }
            }

            // 계약의 사원코드도 수집
            for (ContractMaster cm : contractMap.values()) {
                if (cm.getRecruitEmployeeCode() != null) empCodes.add(cm.getRecruitEmployeeCode());
            }

            Map<String, String> empNameMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> empCodeList = new ArrayList<>(empCodes);
                for (int i = 0; i < empCodeList.size(); i += 2000) {
                    List<String> chunk = empCodeList.subList(i, Math.min(i + 2000, empCodeList.size()));
                    employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e ->
                            empNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
                }
            }

            for (Dto3_CollectionTransfer dto : dtoList) {
                dto.setPreviousCollectionEmployeeName(empNameMap.getOrDefault(dto.getPreviousCollectionEmployeeCode(), ""));
                dto.setCurrentCollectionEmployeeName(empNameMap.getOrDefault(dto.getCurrentCollectionEmployeeCode(), ""));
                dto.setInsuranceCompanyName(getInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));

                ContractMaster cm = contractMap.get(dto.getInsuranceCompanyCode() + "|" + dto.getPolicyNumber());
                if (cm != null) {
                    dto.setProductName(cm.getProductName());
                    dto.setOriginalPremium(cm.getOriginalPremium());
                    dto.setMonthlyConvertedPremium(cm.getMonthlyConvertedPremium());
                    dto.setPaymentCycle(cm.getPaymentCycle());
                    dto.setContractDate(cm.getContractDate());
                    dto.setMaturityDate(cm.getMaturityDate());
                    dto.setContractStatus(cm.getContractStatus());
                    dto.setStatus(cm.getStatus());
                    dto.setContractorName(cm.getContractorName());
                    dto.setInsuredName(cm.getInsuredName());
                    dto.setLastPaymentDate(cm.getLastPaymentDate());
                    dto.setLastPaymentMonth(cm.getLastPaymentMonth());
                    dto.setRecruitEmployeeCode(cm.getRecruitEmployeeCode());
                    dto.setRecruitEmployeeName(empNameMap.getOrDefault(cm.getRecruitEmployeeCode(), ""));
                }
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("수금이관 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    // ========== 7. 유지율(확정) FP별 ==========

    public ResponseRetentionRatePage searchRetentionRateResponse(
            String storeCode, String employeeCode, String employeeName,
            String calculationMonth, String insuranceCompanyCode, String insuranceTypeCode,
            String employmentStatus, String personnelAttentionStatus, String searchCriteria) {

        ResponseRetentionRatePage response = new ResponseRetentionRatePage();
        try {
            long t0 = System.currentTimeMillis();
            if (!StringUtils.hasText(calculationMonth)) {
                response.setResult(false);
                response.setMessage("산출년월은 필수입니다.");
                return response;
            }

            // 조직 필터: ClosingDataCacheService (특정 월도 또는 인메모리 캐시)
            Set<String> orgEmployeeCodes = null;
            if (StringUtils.hasText(storeCode)) {
                orgEmployeeCodes = new HashSet<>(closingDataCacheService.getOrgEmployeeCodes(storeCode, true));
                log.debug("유지율(확정) 캐시 사원: {} 명", orgEmployeeCodes.size());
            }
            long t1 = System.currentTimeMillis();
            log.info("[PERF-RR] orgFilter: {}ms, {}명 (캐시)", t1 - t0, orgEmployeeCodes != null ? orgEmployeeCodes.size() : 0);

            // 유지율 03 조회 — 월별 캐시 사용 (유지율 테이블은 월별 스냅샷, 변경 불가)
            Map<String, List<ContractMaintenanceRate03InsuranceCompanyBy>> cache = getRetentionRate03Cache(calculationMonth);
            List<ContractMaintenanceRate03InsuranceCompanyBy> rateList;
            // 보험사 필터: 특정 보험사코드 또는 생보/손보 유형코드
            java.util.function.Predicate<ContractMaintenanceRate03InsuranceCompanyBy> insurerFilter = r -> true;
            if (StringUtils.hasText(insuranceCompanyCode)) {
                insurerFilter = r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode());
            } else if (StringUtils.hasText(insuranceTypeCode)) {
                String prefix = "life".equals(insuranceTypeCode) ? "ISR1" : "nonlife".equals(insuranceTypeCode) ? "ISR2" : null;
                if (prefix != null) {
                    final String p = prefix;
                    insurerFilter = r -> r.getInsuranceCompanyCode() != null && r.getInsuranceCompanyCode().startsWith(p);
                }
            }

            if (StringUtils.hasText(employeeCode)) {
                rateList = new ArrayList<>(cache.getOrDefault(employeeCode, Collections.emptyList()));
                rateList = rateList.stream().filter(insurerFilter).collect(Collectors.toList());
            } else if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                rateList = new ArrayList<>();
                for (String code : orgEmployeeCodes) {
                    List<ContractMaintenanceRate03InsuranceCompanyBy> empRates = cache.get(code);
                    if (empRates != null) rateList.addAll(empRates);
                }
                rateList = rateList.stream().filter(insurerFilter).collect(Collectors.toList());
            } else if (orgEmployeeCodes != null) {
                rateList = Collections.emptyList();
            } else {
                rateList = new ArrayList<>();
                for (List<ContractMaintenanceRate03InsuranceCompanyBy> v : cache.values()) {
                    rateList.addAll(v);
                }
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = rateList.stream()
                            .filter(r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode()))
                            .collect(Collectors.toList());
                }
            }
            long t2 = System.currentTimeMillis();
            log.info("[PERF-RR] 유지율03 캐시조회: {}ms, {}건", t2 - t1, rateList.size());

            List<Dto0_RetentionRate> dtoList = rateList.stream()
                    .map(Dto0_RetentionRate::new)
                    .collect(Collectors.toList());

            // enrichment: 사원정보 + 보험사명 — 인메모리 캐시 사용 (DB 조회 0회)
            Map<String, String> insuranceNameMap = insuranceNameCache;
            long t3 = System.currentTimeMillis();
            log.info("[PERF-RR] enrichment setup: {}ms (캐시, DB 0회)", t3 - t2);

            // 사원 enrichment — 인메모리 캐시 직접 사용
            Iterator<Dto0_RetentionRate> it = dtoList.iterator();
            while (it.hasNext()) {
                Dto0_RetentionRate dto = it.next();
                dto.setInsuranceCompanyName(getInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));

                SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(dto.getRecruitEmployeeCode());
                if (ce != null) {
                    dto.setRecruitEmployeeName(ce.getEmployeeName());
                    dto.setPositionName(ce.getColUnnamed());
                    dto.setBusinessUnitName(ce.getBusinessUnitName());
                    dto.setHeadquartersName(ce.getHeadquartersName());
                    dto.setSubBranchName(ce.getSubBranchName());
                    dto.setCenterName(ce.getName());
                    dto.setTeamName(ce.getTeamName());
                    // 요약행 GROUP BY용 조직 코드
                    dto.setBusinessUnitCode(ce.getBusinessUnitCode());
                    dto.setHeadquartersCode(ce.getHeadquartersCode());
                    dto.setSubBranchCode(ce.getSubBranchCode());

                    // 사원명 필터
                    if (StringUtils.hasText(employeeName) && (ce.getEmployeeName() == null || !ce.getEmployeeName().contains(employeeName))) {
                        it.remove();
                        continue;
                    }
                }
            }

            // MegaNet 기준: 개별 회차(2~25) 모집고/유지고 전부 0인 사원 제외
            // 누적(col2_6 등)은 개별 회차의 합산이므로 개별이 전부 0이면 제외
            dtoList.removeIf(dto ->
                    isZeroOrNull(dto.getCol2()) && isZeroOrNull(dto.getCol2_Maintenance())
                            && isZeroOrNull(dto.getCol4()) && isZeroOrNull(dto.getCol4_Maintenance())
                            && isZeroOrNull(dto.getCol7()) && isZeroOrNull(dto.getCol7_Maintenance())
                            && isZeroOrNull(dto.getCol13()) && isZeroOrNull(dto.getCol13_Maintenance())
                            && isZeroOrNull(dto.getCol14()) && isZeroOrNull(dto.getCol14_Maintenance())
                            && isZeroOrNull(dto.getCol18()) && isZeroOrNull(dto.getCol18_Maintenance())
                            && isZeroOrNull(dto.getCol19()) && isZeroOrNull(dto.getCol19_Maintenance())
                            && isZeroOrNull(dto.getCol24()) && isZeroOrNull(dto.getCol24_Maintenance())
                            && isZeroOrNull(dto.getCol25()) && isZeroOrNull(dto.getCol25_Maintenance()));

            // SP P_계약_유지율_01_조회 기준: 요약행 4단계 생성
            // 순서4=0: 전체합계, 1: 사업단합계, 2: 본부합계, 3: 지점합계
            List<Dto0_RetentionRate> summaryRows = buildRetentionRateSummaryRows(dtoList, calculationMonth);
            List<Dto0_RetentionRate> allRows = new ArrayList<>(summaryRows);
            allRows.addAll(dtoList);
            // searchCriteria에 따라 요약행/FP행 필터링
            allRows = filterBySearchCriteria(allRows, searchCriteria);
            // SP ORDER BY 순서3, 순서4 — 요약행이 앞에, 개인FP가 뒤에
            allRows.sort(Comparator
                    .comparing((Dto0_RetentionRate d) -> d.getSortOrder3() != null ? d.getSortOrder3() : Integer.MAX_VALUE)
                    .thenComparing(d -> d.getSortOrder4() != null ? d.getSortOrder4() : Integer.MAX_VALUE));

            // 유지율 구분별 계약기간 조회
            List<ContractMaintenanceRateTypeByContractGG> termList = contractMaintenanceRateTypeByContractGGQdslRepository.search(calculationMonth);
            long t5 = System.currentTimeMillis();
            log.info("[PERF-RR] filter+term조회: {}ms", t5 - t3);
            log.info("[PERF-RR] 전체: {}ms, FP={}건, 요약={}건", t5 - t0, dtoList.size(), summaryRows.size());
            List<Dto0_RetentionRate.Term> termDtoList = termList.stream()
                    .map(Dto0_RetentionRate.Term::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(allRows);
            response.setTermContent(termDtoList);
            response.setTotalElements(allRows.size());
            response.setTotalPages(1);
            response.setSize(allRows.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("유지율(확정) FP별 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    // ========== 8. 유지율(고액) FP별 ==========

    public ResponseRetentionRatePage searchRetentionRateHighResponse(
            String storeCode, String employeeCode, String employeeName,
            String calculationMonth, String insuranceCompanyCode, String insuranceTypeCode,
            String employmentStatus, String personnelAttentionStatus, String searchCriteria) {

        ResponseRetentionRatePage response = new ResponseRetentionRatePage();
        try {
            if (!StringUtils.hasText(calculationMonth)) {
                response.setResult(false);
                response.setMessage("산출년월은 필수입니다.");
                return response;
            }

            // 조직 필터: ClosingDataCacheService (유지율(확정)과 동일 로직)
            Set<String> orgEmployeeCodes = null;
            if (StringUtils.hasText(storeCode)) {
                orgEmployeeCodes = new HashSet<>(closingDataCacheService.getOrgEmployeeCodes(storeCode, true));
                log.debug("유지율(고액) 캐시 사원: {} 명", orgEmployeeCodes.size());
            }

            // 고액계약 유지율 03 조회 — 월별 캐시 사용
            Map<String, List<ContractMaintenanceRate03InsuranceCompanyByGOContract>> goCache = getRetentionRate03GOCache(calculationMonth);
            // 보험사 필터: 특정 보험사코드 또는 생보/손보 유형코드
            java.util.function.Predicate<ContractMaintenanceRate03InsuranceCompanyByGOContract> goInsurerFilter = r -> true;
            if (StringUtils.hasText(insuranceCompanyCode)) {
                goInsurerFilter = r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode());
            } else if (StringUtils.hasText(insuranceTypeCode)) {
                String prefix = "life".equals(insuranceTypeCode) ? "ISR1" : "nonlife".equals(insuranceTypeCode) ? "ISR2" : null;
                if (prefix != null) {
                    final String p = prefix;
                    goInsurerFilter = r -> r.getInsuranceCompanyCode() != null && r.getInsuranceCompanyCode().startsWith(p);
                }
            }
            List<ContractMaintenanceRate03InsuranceCompanyByGOContract> rateList;
            if (StringUtils.hasText(employeeCode)) {
                rateList = new ArrayList<>(goCache.getOrDefault(employeeCode, Collections.emptyList()));
                rateList = rateList.stream().filter(goInsurerFilter).collect(Collectors.toList());
            } else if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                rateList = new ArrayList<>();
                for (String code : orgEmployeeCodes) {
                    List<ContractMaintenanceRate03InsuranceCompanyByGOContract> empRates = goCache.get(code);
                    if (empRates != null) rateList.addAll(empRates);
                }
                rateList = rateList.stream().filter(goInsurerFilter).collect(Collectors.toList());
            } else if (orgEmployeeCodes != null) {
                rateList = Collections.emptyList();
            } else {
                rateList = new ArrayList<>();
                for (List<ContractMaintenanceRate03InsuranceCompanyByGOContract> v : goCache.values()) {
                    rateList.addAll(v);
                }
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = rateList.stream()
                            .filter(r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode()))
                            .collect(Collectors.toList());
                }
            }

            List<Dto0_RetentionRate> dtoList = rateList.stream()
                    .map(Dto0_RetentionRate::new)
                    .collect(Collectors.toList());

            // enrichment — 인메모리 캐시 직접 사용 (DB 조회 0회)
            Map<String, String> insuranceNameMap = insuranceNameCache;

            Iterator<Dto0_RetentionRate> it = dtoList.iterator();
            while (it.hasNext()) {
                Dto0_RetentionRate dto = it.next();
                dto.setInsuranceCompanyName(getInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));

                SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(dto.getRecruitEmployeeCode());
                if (ce != null) {
                    dto.setRecruitEmployeeName(ce.getEmployeeName());
                    dto.setPositionName(ce.getColUnnamed());
                    dto.setBusinessUnitName(ce.getBusinessUnitName());
                    dto.setHeadquartersName(ce.getHeadquartersName());
                    dto.setSubBranchName(ce.getSubBranchName());
                    dto.setCenterName(ce.getName());
                    dto.setTeamName(ce.getTeamName());
                    // 요약행 GROUP BY용 조직 코드
                    dto.setBusinessUnitCode(ce.getBusinessUnitCode());
                    dto.setHeadquartersCode(ce.getHeadquartersCode());
                    dto.setSubBranchCode(ce.getSubBranchCode());

                    if (StringUtils.hasText(employeeName) && (ce.getEmployeeName() == null || !ce.getEmployeeName().contains(employeeName))) {
                        it.remove();
                        continue;
                    }
                }
            }

            // MegaNet 기준 모집고/유지고 (2~25회) 전부 0인 사원 제외
            dtoList.removeIf(dto ->
                    isZeroOrNull(dto.getCol2()) && isZeroOrNull(dto.getCol2_Maintenance())
                            && isZeroOrNull(dto.getCol4()) && isZeroOrNull(dto.getCol4_Maintenance())
                            && isZeroOrNull(dto.getCol7()) && isZeroOrNull(dto.getCol7_Maintenance())
                            && isZeroOrNull(dto.getCol13()) && isZeroOrNull(dto.getCol13_Maintenance())
                            && isZeroOrNull(dto.getCol14()) && isZeroOrNull(dto.getCol14_Maintenance())
                            && isZeroOrNull(dto.getCol18()) && isZeroOrNull(dto.getCol18_Maintenance())
                            && isZeroOrNull(dto.getCol19()) && isZeroOrNull(dto.getCol19_Maintenance())
                            && isZeroOrNull(dto.getCol24()) && isZeroOrNull(dto.getCol24_Maintenance())
                            && isZeroOrNull(dto.getCol25()) && isZeroOrNull(dto.getCol25_Maintenance())
                            && isZeroOrNull(dto.getCol2_6()) && isZeroOrNull(dto.getCol2_6_Maintenance())
                            && isZeroOrNull(dto.getCol2_13()) && isZeroOrNull(dto.getCol2_13_Maintenance())
                            && isZeroOrNull(dto.getCol2_19()) && isZeroOrNull(dto.getCol2_19_Maintenance())
                            && isZeroOrNull(dto.getCol2_25()) && isZeroOrNull(dto.getCol2_25_Maintenance()));

            // SP P_계약_유지율_01_고액계약_조회 기준: 요약행 4단계 생성 (유지율(확정)과 동일)
            List<Dto0_RetentionRate> summaryRows = buildRetentionRateSummaryRows(dtoList, calculationMonth);
            List<Dto0_RetentionRate> allRows = new ArrayList<>(summaryRows);
            allRows.addAll(dtoList);
            // searchCriteria에 따라 요약행/FP행 필터링
            allRows = filterBySearchCriteria(allRows, searchCriteria);
            allRows.sort(Comparator
                    .comparing((Dto0_RetentionRate d) -> d.getSortOrder3() != null ? d.getSortOrder3() : Integer.MAX_VALUE)
                    .thenComparing(d -> d.getSortOrder4() != null ? d.getSortOrder4() : Integer.MAX_VALUE));

            List<ContractMaintenanceRateTypeByContractGG> termList = contractMaintenanceRateTypeByContractGGQdslRepository.search(calculationMonth);
            List<Dto0_RetentionRate.Term> termDtoList = termList.stream()
                    .map(Dto0_RetentionRate.Term::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(allRows);
            response.setTermContent(termDtoList);
            response.setTotalElements(allRows.size());
            response.setTotalPages(1);
            response.setSize(allRows.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("유지율(고액) FP별 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }
}

