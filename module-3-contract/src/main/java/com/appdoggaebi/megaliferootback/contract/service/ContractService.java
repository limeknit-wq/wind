package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.contract.domain.dto.*;
import com.appdoggaebi.megaliferootback.contract.domain.entity.*;
import com.appdoggaebi.megaliferootback.contract.domain.response.*;
import com.appdoggaebi.megaliferootback.contract.repository.*;
import com.appdoggaebi.megaliferootback.contract.repository.spec.*;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import com.appdoggaebi.megaliferootback.commission.repository.RichInsuranceCompanyByPaymentStandardRepository;
import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.common.repository.CommonCodeRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.common.domain.entity.CommonCode;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import com.querydsl.core.BooleanBuilder;
import com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterGa;

import java.util.*;
import jakarta.annotation.PostConstruct;
import java.util.stream.Collectors;

import static com.appdoggaebi.megaliferootback.contract.repository.ContractMasterGaQueryRepository.*;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ContractService {

    /** 보험사명 캐시 (서버 시작 시 1회 로드) */
    private volatile Map<String, String> insuranceNameCache;

    /** 유지율03 월별 캐시 — key: 산출년월, value: recruitEmployeeCode → List<Entity> */
    private volatile String retentionRate03CachedMonth;
    private volatile Map<String, List<ContractMaintenanceRate03InsuranceCompanyBy>> retentionRate03Cache;

    /** 유지율03 고액계약 월별 캐시 */
    private volatile String retentionRate03GOCachedMonth;
    private volatile Map<String, List<ContractMaintenanceRate03InsuranceCompanyByGOContract>> retentionRate03GOCache;

    /** 마감 점포 스냅샷 캐시 (서버 시작 시 1회 로드) — key: 월도, value: (점포→부모 맵) */
    private volatile Map<String, Map<String, String>> closingStoreCache = Map.of();

    private final ContractMasterRepository contractMasterRepository;
    private final ContractMasterGaRepository contractMasterGaRepository;
    private final ContractStatusHistoryRepository contractStatusHistoryRepository;
    private final ContractMasterEndorsementRepository contractMasterEndorsementRepository;
    private final CollectionInfoRepository collectionInfoRepository;
    private final CommissionShareHolderQueryRepository commissionShareHolderQueryRepository;
    private final CommissionShareHolderQdslRepository commissionShareHolderQdslRepository;
    private final ContractMasterCollectionTransferHistoryRepository collectionTransferHistoryRepository;
    private final ContractMaintenanceRate03Repository maintenanceRate03Repository;
    private final ContractMaintenanceRate03GOContractRepository maintenanceRate03GOContractRepository;
    private final ContractMaintenanceRateTypeByContractGGRepository maintenanceRateTypeRepository;
    private final InsuranceProductComparisonRepository insuranceProductComparisonRepository;
    private final EmployeeRepository employeeRepository;
    private final StoreMasterRepository storeMasterRepository;
    /** 조직 필터 공통 서비스 — 사용법은 OrgFilterService 인터페이스 Javadoc 참고 */
    private final OrgFilterService orgFilterService;
    private final CommonCodeRepository commonCodeRepository;
    private final RichInsuranceCompanyByPaymentStandardRepository richInsuranceCompanyRepository;
    private final SyClosingStoreMasterRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;
    private final ContractMasterGaQueryRepository contractMasterGaQueryRepository;
    private final JdbcTemplate jdbcTemplate;

    @PostConstruct
    void initCaches() {
        insuranceNameCache = Collections.unmodifiableMap(loadInsuranceNameMap());
        log.info("보험사명 캐시 초기화 완료: {}건", insuranceNameCache.size());
        ensurePerformanceIndexes();
    }

    /** 마감 점포 스냅샷 캐시 — lazy 초기화 (첫 요청 시 1회 로드) */
    private Map<String, Map<String, String>> ensureClosingStoreCache() {
        if (!closingStoreCache.isEmpty()) return closingStoreCache;
        synchronized (this) {
            if (!closingStoreCache.isEmpty()) return closingStoreCache;
            long t0 = System.currentTimeMillis();
            List<SyClosingStoreMaster> allStores = syClosingStoreMasterRepository.findAll();
            Map<String, Map<String, String>> storeMap = new HashMap<>();
            for (SyClosingStoreMaster s : allStores) {
                if (!"F".equals(s.getUseYn())) {
                    storeMap.computeIfAbsent(s.getPerformanceMonth(), k -> new HashMap<>())
                            .put(s.getStoreCode(), s.getDirectStoreCode());
                }
            }
            closingStoreCache = storeMap;
            log.info("마감 점포 스냅샷 캐시 lazy 초기화: {}ms, {}건, {}월도",
                    System.currentTimeMillis() - t0, allStores.size(), storeMap.size());
            return closingStoreCache;
        }
    }

    /** 성능 최적화 인덱스 생성 (이미 존재하면 무시) */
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
            // 계약마스터 — 최종납입월도 (미유지 조회용)
            {"idx_계약마스터_최종납입월도", "계약마스터", "최종납입월도"},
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
    }

    /** 유지율03 캐시 조회 — 월도별 전체 로딩 + employeeCode 기준 Map 캐시 */
    private Map<String, List<ContractMaintenanceRate03InsuranceCompanyBy>> getRetentionRate03Cache(String month) {
        if (month.equals(retentionRate03CachedMonth) && retentionRate03Cache != null) {
            return retentionRate03Cache;
        }
        long t = System.currentTimeMillis();
        List<ContractMaintenanceRate03InsuranceCompanyBy> all = maintenanceRate03Repository.findByColUnnamed(month);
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
        List<ContractMaintenanceRate03InsuranceCompanyByGOContract> all = maintenanceRate03GOContractRepository.findByColUnnamed(month);
        Map<String, List<ContractMaintenanceRate03InsuranceCompanyByGOContract>> map = new HashMap<>();
        for (ContractMaintenanceRate03InsuranceCompanyByGOContract r : all) {
            map.computeIfAbsent(r.getRecruitEmployeeCode(), k -> new ArrayList<>()).add(r);
        }
        retentionRate03GOCache = map;
        retentionRate03GOCachedMonth = month;
        log.info("[PERF-RR] 유지율03GO 캐시 로딩: {}ms, {}건 → {}명", System.currentTimeMillis() - t, all.size(), map.size());
        return map;
    }

    /**
     * 계약마스터 목록 조회 (다중 필터) — 사원코드 자체 해석
     */
    public List<ContractMaster> searchContractsAll(
            String insuranceCompanyCode, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractorName, String insuredName,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productGroup,
            String storeCode, String collectionStatus, String contractTransferType,
            String managementMode) {
        // managementMode 기본값 = "1" (수금사원) — MegaNet 기본 초기관리구분
        if (!StringUtils.hasText(managementMode)) managementMode = "1";
        Set<String> orgEmployeeCodes = resolveOrgEmpCodes(storeCode, contractDateFrom, contractDateTo, managementMode);
        return searchContractsAll(insuranceCompanyCode, policyNumber,
                contractDateFrom, contractDateTo, contractStatus, contractorName, insuredName,
                recruitEmployeeCode, collectionEmployeeCode, contractType, insuranceTypeCode,
                productGroup, collectionStatus, contractTransferType, null, null, managementMode, orgEmployeeCodes);
    }

    /**
     * 계약마스터 목록 조회 (다중 필터) — 사원코드 외부 주입 (중복 해석 방지)
     */
    public List<ContractMaster> searchContractsAll(
            String insuranceCompanyCode, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractorName, String insuredName,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productGroup,
            String collectionStatus, String contractTransferType,
            String lastPaymentMonthFrom, String lastPaymentMonthTo,
            String managementMode, Set<String> orgEmployeeCodes) {

        Specification<ContractMaster> baseSpec = Specification
                .where(ContractMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                .and(ContractMasterSpecification.policyNumberEquals(policyNumber))
                .and(ContractMasterSpecification.contractDateBetween(contractDateFrom, contractDateTo))
                .and(ContractMasterSpecification.contractStatusEquals(contractStatus))
                .and(ContractMasterSpecification.contractorNameContains(contractorName))
                .and(ContractMasterSpecification.insuredNameContains(insuredName))
                .and(ContractMasterSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(ContractMasterSpecification.collectionEmployeeCodeEquals(collectionEmployeeCode))
                .and(ContractMasterSpecification.contractTypeEquals(contractType))
                .and(ContractMasterSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                .and(ContractMasterSpecification.productGroupEquals(productGroup))
                .and(ContractMasterSpecification.collectionStatusEquals(collectionStatus))
                .and(ContractMasterSpecification.contractTransferTypeEquals(contractTransferType))
                .and(ContractMasterSpecification.lastPaymentMonthBetween(lastPaymentMonthFrom, lastPaymentMonthTo));

        if (orgEmployeeCodes == null) {
            return contractMasterRepository.findAll(baseSpec);
        }

        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // IN절 청크 분할 (MSSQL 2100 제한 대응) — managementMode에 따라 필드 선택
        // 계약마스터는 대형 테이블 → 500청크가 MSSQL 옵티마이저에 유리 (인덱스 시크 유도)
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        int cmChunk = 500;
        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();

        if ("2".equals(managementMode)) {
            // 모집사원코드만
            for (int i = 0; i < codeList.size(); i += cmChunk) {
                List<String> chunk = codeList.subList(i, Math.min(i + cmChunk, codeList.size()));
                contractMasterRepository.findAll(baseSpec.and(
                        ContractMasterSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> merged.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
        } else if ("1".equals(managementMode)) {
            // 수금사원코드만
            for (int i = 0; i < codeList.size(); i += cmChunk) {
                List<String> chunk = codeList.subList(i, Math.min(i + cmChunk, codeList.size()));
                contractMasterRepository.findAll(baseSpec.and(
                        ContractMasterSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> merged.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
        } else {
            // 양쪽 OR: 모집 + 수금 각각 청크 분할 후 합집합
            for (int i = 0; i < codeList.size(); i += cmChunk) {
                List<String> chunk = codeList.subList(i, Math.min(i + cmChunk, codeList.size()));
                contractMasterRepository.findAll(baseSpec.and(
                        ContractMasterSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> merged.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
            for (int i = 0; i < codeList.size(); i += cmChunk) {
                List<String> chunk = codeList.subList(i, Math.min(i + cmChunk, codeList.size()));
                contractMasterRepository.findAll(baseSpec.and(
                        ContractMasterSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> merged.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
        }

        return new ArrayList<>(merged.values());
    }

    /**
     * 계약마스터_GA 목록 조회 (다중 필터) — 사원코드 자체 해석
     */
    public List<ContractMasterGa> searchContractsGaAll(
            String partnerCompany, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractor, String insured,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productCategory,
            String storeCode, String paymentMethod, String managementMode) {
        // managementMode 기본값 = "1" (수금사원) — MegaNet 기본 초기관리구분
        if (!StringUtils.hasText(managementMode)) managementMode = "1";
        Set<String> orgEmployeeCodes = resolveOrgEmpCodes(storeCode, contractDateFrom, contractDateTo, managementMode);
        return searchContractsGaAll(partnerCompany, policyNumber,
                contractDateFrom, contractDateTo, contractStatus, contractor, insured,
                recruitEmployeeCode, collectionEmployeeCode, contractType, insuranceTypeCode,
                productCategory, paymentMethod, managementMode, orgEmployeeCodes);
    }

    /**
     * 계약마스터_GA 목록 조회 (다중 필터) — 사원코드 외부 주입 (중복 해석 방지)
     */
    public List<ContractMasterGa> searchContractsGaAll(
            String partnerCompany, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractor, String insured,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productCategory,
            String paymentMethod, String managementMode, Set<String> orgEmployeeCodes) {
        return searchContractsGaAll(partnerCompany, policyNumber, contractDateFrom, contractDateTo,
                contractStatus, contractor, insured, recruitEmployeeCode, collectionEmployeeCode,
                contractType, insuranceTypeCode, productCategory, paymentMethod, managementMode,
                orgEmployeeCodes, false);
    }

    public List<ContractMasterGa> searchContractsGaAll(
            String partnerCompany, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractor, String insured,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productCategory,
            String paymentMethod, String managementMode, Set<String> orgEmployeeCodes,
            boolean simpleRegistrationOnly) {

        long ga0 = System.currentTimeMillis();

        Specification<ContractMasterGa> baseSpec = Specification
                .where(ContractMasterGaSpecification.partnerCompanyEquals(partnerCompany))
                .and(ContractMasterGaSpecification.policyNumberEquals(policyNumber))
                .and(ContractMasterGaSpecification.contractDateBetween(contractDateFrom, contractDateTo))
                .and(ContractMasterGaSpecification.contractStatusEquals(contractStatus))
                .and(ContractMasterGaSpecification.contractorContains(contractor))
                .and(ContractMasterGaSpecification.insuredContains(insured))
                .and(ContractMasterGaSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(ContractMasterGaSpecification.collectionEmployeeCodeEquals(collectionEmployeeCode))
                .and(ContractMasterGaSpecification.contractTypeEquals(contractType))
                .and(ContractMasterGaSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                .and(ContractMasterGaSpecification.productCategoryEquals(productCategory))
                .and(ContractMasterGaSpecification.paymentMethodEquals(paymentMethod));

        if (simpleRegistrationOnly) {
            baseSpec = baseSpec.and(ContractMasterGaSpecification.simpleRegistrationOnly());
        }

        if (orgEmployeeCodes == null) {
            return contractMasterGaRepository.findAll(baseSpec);
        }

        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // IN절 청크 분할 (MSSQL 2100 제한 대응) — managementMode에 따라 필드 선택
        // 계약마스터_GA도 대형 테이블 → 500청크가 MSSQL 옵티마이저에 유리
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        int cmChunk = 500;
        LinkedHashMap<Integer, ContractMasterGa> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        if ("2".equals(managementMode)) {
            // 모집사원코드만
            for (int i = 0; i < codeList.size(); i += cmChunk) {
                List<String> chunk = codeList.subList(i, Math.min(i + cmChunk, codeList.size()));
                long ct0 = System.currentTimeMillis();
                contractMasterGaRepository.findAll(baseSpec.and(
                        ContractMasterGaSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> merged.putIfAbsent(c.getContractCode(), c));
                chunkCount++;
                log.info("[PERF-GA] chunk#{} 모집 {}건 쿼리: {}ms", chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
        } else if ("1".equals(managementMode)) {
            // 수금사원코드만
            for (int i = 0; i < codeList.size(); i += cmChunk) {
                List<String> chunk = codeList.subList(i, Math.min(i + cmChunk, codeList.size()));
                long ct0 = System.currentTimeMillis();
                contractMasterGaRepository.findAll(baseSpec.and(
                        ContractMasterGaSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> merged.putIfAbsent(c.getContractCode(), c));
                chunkCount++;
                log.info("[PERF-GA] chunk#{} 수금 {}건 쿼리: {}ms", chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
        } else {
            // 양쪽 OR: 모집 + 수금 각각 청크 분할 후 합집합
            for (int i = 0; i < codeList.size(); i += cmChunk) {
                List<String> chunk = codeList.subList(i, Math.min(i + cmChunk, codeList.size()));
                long ct0 = System.currentTimeMillis();
                contractMasterGaRepository.findAll(baseSpec.and(
                        ContractMasterGaSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> merged.putIfAbsent(c.getContractCode(), c));
                chunkCount++;
                log.info("[PERF-GA] chunk#{} 모집 {}건 쿼리: {}ms", chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
            for (int i = 0; i < codeList.size(); i += cmChunk) {
                List<String> chunk = codeList.subList(i, Math.min(i + cmChunk, codeList.size()));
                long ct0 = System.currentTimeMillis();
                contractMasterGaRepository.findAll(baseSpec.and(
                        ContractMasterGaSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> merged.putIfAbsent(c.getContractCode(), c));
                chunkCount++;
                log.info("[PERF-GA] chunk#{} 수금 {}건 쿼리: {}ms", chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
        }

        log.info("[PERF-GA] 전체: {}ms, {}청크, 결과 {}건", System.currentTimeMillis() - ga0, chunkCount, merged.size());
        return new ArrayList<>(merged.values());
    }

    /**
     * 계약마스터 단건 조회 (보험사코드 + 증권번호)
     */
    public Optional<ContractMaster> findByContractId(String insuranceCompanyCode, String policyNumber) {
        ContractMaster.Id id = new ContractMaster.Id(insuranceCompanyCode, policyNumber);
        return contractMasterRepository.findById(id);
    }

    /**
     * 계약마스터_GA 단건 조회 (계약코드)
     */
    public Optional<ContractMasterGa> findGaByContractCode(Integer contractCode) {
        return contractMasterGaRepository.findById(contractCode);
    }

    /**
     * 계약 등록
     */
    @Transactional
    public ContractMaster registerContract(ContractMaster contractMaster) {
        return contractMasterRepository.save(contractMaster);
    }

    /**
     * 계약_GA 등록
     */
    @Transactional
    public ContractMasterGa registerContractGa(ContractMasterGa contractMasterGa) {
        return contractMasterGaRepository.save(contractMasterGa);
    }

    /**
     * 계약상태이력 조회
     */
    public List<ContractStatusHistory> findStatusHistories(String insuranceCompanyCode, String policyNumber) {
        return contractStatusHistoryRepository
                .findByInsuranceCompanyCodeAndPolicyNumberOrderBySerialNumberDesc(
                        insuranceCompanyCode, policyNumber);
    }

    /**
     * 계약마스터_배서_GA 조회
     */
    public List<ContractMasterEndorsement> findEndorsements(String insuranceCompanyCode, String policyNumber) {
        return contractMasterEndorsementRepository
                .findByInsuranceCompanyCodeAndPolicyNumber(insuranceCompanyCode, policyNumber);
    }

    /**
     * 계약마스터_배서_GA 단건 조회 (계약코드)
     */
    public List<ContractMasterEndorsement> findEndorsementsByContractCode(Integer contractCode) {
        return contractMasterEndorsementRepository.findByContractCode(contractCode);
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
            Pageable pageable) {

        ResponseContractMasterPage response = new ResponseContractMasterPage();
        try {
            long t0 = System.currentTimeMillis();

            // 사원코드 해석 1회 — CM/GA 공용
            Set<String> orgEmpCodes = resolveOrgEmpCodes(storeCode, contractDateFrom, contractDateTo, managementMode);

            // 1. ContractMaster 조회
            List<ContractMaster> allResults = searchContractsAll(
                    insuranceCompanyCode, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractorName, insuredName,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productGroup,
                    collectionStatus, contractTransferType,
                    lastPaymentMonthFrom, lastPaymentMonthTo,
                    managementMode, orgEmpCodes);
            long t1 = System.currentTimeMillis();
            log.info("[PERF] searchContractsAll: {}ms, {}건", t1 - t0, allResults.size());

            // 2. ContractMasterGa UNION 조회 (MegaNet SQL과 동일)
            List<ContractMasterGa> gaResults = searchContractsGaAll(
                    insuranceCompanyCode, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractorName, insuredName,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productGroup,
                    null, managementMode, orgEmpCodes);
            long t2 = System.currentTimeMillis();
            log.info("[PERF] searchContractsGaAll: {}ms, {}건", t2 - t1, gaResults.size());

            // 3. DTO 변환 + UNION 합침 (ContractMaster 우선, composite key로 중복 제거)
            LinkedHashMap<String, DtoContractMaster> merged = new LinkedHashMap<>();
            for (ContractMaster cm : allResults) {
                merged.put(cm.getInsuranceCompanyCode() + "|" + cm.getPolicyNumber(), new DtoContractMaster(cm));
            }
            for (ContractMasterGa ga : gaResults) {
                String key = ga.getPartnerCompany() + "|" + ga.getPolicyNumber();
                merged.putIfAbsent(key, new DtoContractMaster(ga));
            }
            // 4. DTO 레벨 필터: GA 레코드의 원수사 미응답 건 제외
            // contractDetailStatus=01(미결) + contractStatusInsurer 빈값/null → 제외
            // contractDetailStatus=06(반송) + contractStatusInsurer 빈값/null → 제외
            List<DtoContractMaster> dtoList = merged.values().stream()
                    .filter(dto -> {
                        String detail = dto.getContractDetailStatus() != null ? dto.getContractDetailStatus().trim() : "";
                        String insurer = dto.getContractStatusInsurer() != null ? dto.getContractStatusInsurer().trim() : "";
                        if (("01".equals(detail) || "06".equals(detail)) && insurer.isEmpty()) {
                            return false;
                        }
                        return true;
                    })
                    .collect(Collectors.toList());

            enrichDtoList(dtoList, contractDateFrom);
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
            boolean simpleRegistrationOnly,
            Pageable pageable) {

        ResponseContractMasterGaPage response = new ResponseContractMasterGaPage();
        try {
            long t0 = System.currentTimeMillis();
            if (!StringUtils.hasText(managementMode)) managementMode = "1";

            // 전체 조회 (QueryDSL 청크 방식 — 프론트에서 페이지네이션)
            Set<String> orgEmpCodes = resolveOrgEmpCodes(storeCode, contractDateFrom, contractDateTo, managementMode);
            long t1 = System.currentTimeMillis();
            log.info("[PERF-GA-RESP] resolveOrgEmpCodes: {}ms, {}명", t1 - t0,
                    orgEmpCodes != null ? orgEmpCodes.size() : -1);

            List<ContractMasterGa> allResults = contractMasterGaQueryRepository.searchAll(
                    partnerCompany, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractor, insured,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productCategory,
                    paymentMethod, managementMode, orgEmpCodes, simpleRegistrationOnly);

            long t2 = System.currentTimeMillis();
            log.info("[PERF-GA-RESP] QueryDSL searchAll: {}ms, {}건", t2 - t1, allResults.size());

            // DTO 변환
            List<DtoContractMasterGa> dtoList = allResults.stream()
                    .map(DtoContractMasterGa::new)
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
            Optional<ContractMaster> optional = findByContractId(insuranceCompanyCode, policyNumber);
            if (optional.isPresent()) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new DtoContractMaster(optional.get()));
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
     * 계약마스터_GA 단건 조회 - Response 반환
     */
    public ResponseContractMasterGa findGaByContractCodeResponse(Integer contractCode) {
        ResponseContractMasterGa response = new ResponseContractMasterGa();
        try {
            Optional<ContractMasterGa> optional = findGaByContractCode(contractCode);
            if (optional.isPresent()) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new DtoContractMasterGa(optional.get()));
            } else {
                response.setResult(false);
                response.setMessage("데이터를 찾을 수 없습니다.");
            }
        } catch (Exception e) {
            log.error("계약마스터_GA 단건 조회 실패", e);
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
            ContractMaster saved = registerContract(contractMaster);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoContractMaster(saved));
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
            ContractMasterGa saved = registerContractGa(contractMasterGa);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoContractMasterGa(saved));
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
            List<ContractStatusHistory> histories = findStatusHistories(insuranceCompanyCode, policyNumber);
            List<DtoContractStatusHistory> dtoList = histories.stream()
                    .map(DtoContractStatusHistory::new)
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
     * 계약마스터_배서_GA 조회 - Response 반환
     */
    public ResponseContractMasterEndorsementPage findEndorsementsResponse(String insuranceCompanyCode, String policyNumber) {
        ResponseContractMasterEndorsementPage response = new ResponseContractMasterEndorsementPage();
        try {
            List<ContractMasterEndorsement> endorsements = findEndorsements(insuranceCompanyCode, policyNumber);
            List<DtoContractMasterEndorsement> dtoList = endorsements.stream()
                    .map(DtoContractMasterEndorsement::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약마스터_배서_GA 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약마스터_배서_GA 조회 (계약코드) - Response 반환
     */
    public ResponseContractMasterEndorsementPage findEndorsementsByContractCodeResponse(Integer contractCode) {
        ResponseContractMasterEndorsementPage response = new ResponseContractMasterEndorsementPage();
        try {
            List<ContractMasterEndorsement> endorsements = findEndorsementsByContractCode(contractCode);
            List<DtoContractMasterEndorsement> dtoList = endorsements.stream()
                    .map(DtoContractMasterEndorsement::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약마스터_배서_GA 조회(계약코드) 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 날짜 범위에 포함되는 모든 월도의 마감 스냅샷에서 사원코드 합집합 조회.
     * 예: 20260101~20260331 → 202601, 202602, 202603 각각의 스냅샷에서 사원코드를 모아 합침.
     * 어떤 월도든 하나라도 스냅샷이 있으면 그 결과를 사용하고, 전혀 없으면 null 반환 (폴백).
     */
    /**
     * 현재 Employee 테이블에서 storeCode + directStore 양쪽으로 사원코드 해석
     * 수금이관 대응: 마감 스냅샷에 없는 현재 담당 사원도 포함 //
     */
    private Set<String> getCurrentEmpCodes(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return Collections.emptySet();
        Set<String> descendantCodes = orgFilterService.findDescendantStoreCodes(storeCode);
        Set<String> empCodes = new HashSet<>();
        List<String> storeCodes = new ArrayList<>(descendantCodes);
        int storeChunk = 2000;
        for (int si = 0; si < storeCodes.size(); si += storeChunk) {
            Set<String> chunk = new HashSet<>(storeCodes.subList(si, Math.min(si + storeChunk, storeCodes.size())));
            employeeRepository.findByStoreCodeIn(chunk).forEach(e -> empCodes.add(e.getEmployeeCode()));
            employeeRepository.findByDirectStoreIn(chunk).forEach(e -> empCodes.add(e.getEmployeeCode()));
        }
        return empCodes;
    }

    /**
     * 조직 필터용 사원코드 해석 (1회 호출용 공통 메서드)
     * 마감 스냅샷 우선 → 폴백 현재 사원 → managementMode=1이면 현재 Employee 합집합
     */
    Set<String> resolveOrgEmpCodes(String storeCode, String contractDateFrom, String contractDateTo, String managementMode) {
        long t0 = System.currentTimeMillis();
        Set<String> orgEmployeeCodes = getSnapshotEmpCodes(storeCode, contractDateFrom, contractDateTo);
        if (orgEmployeeCodes == null) {
            orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
        }
        if ("1".equals(managementMode) && StringUtils.hasText(storeCode)) {
            Set<String> currentEmpCodes = getCurrentEmpCodes(storeCode);
            if (orgEmployeeCodes != null) {
                orgEmployeeCodes.addAll(currentEmpCodes);
            } else {
                orgEmployeeCodes = currentEmpCodes;
            }
        }
        log.info("[PERF] resolveOrgEmpCodes: {}ms, {}명", System.currentTimeMillis() - t0,
                orgEmployeeCodes != null ? orgEmployeeCodes.size() : 0);
        return orgEmployeeCodes;
    }

    /** YYYYMM 월도 목록 생성 */
    private List<String> buildMonthList(String normFrom, String normTo) {
        List<String> months = new ArrayList<>();
        if (normFrom == null || normFrom.length() < 6) return months;
        if (normTo == null || normTo.length() < 6) normTo = normFrom;
        int cur = Integer.parseInt(normFrom.substring(0, 4)) * 100 + Integer.parseInt(normFrom.substring(4, 6));
        int end = Integer.parseInt(normTo.substring(0, 4)) * 100 + Integer.parseInt(normTo.substring(4, 6));
        while (cur <= end) {
            months.add(String.format("%06d", cur));
            int y = cur / 100, m = cur % 100;
            if (++m > 12) { m = 1; y++; }
            cur = y * 100 + m;
        }
        return months;
    }

    /** BFS 하위 점포 조회 (캐시된 storeToParent 맵 기반) */
    private Set<String> bfsDescendants(String storeCode, Map<String, String> storeToParent) {
        Set<String> result = new HashSet<>();
        Deque<String> queue = new ArrayDeque<>();
        queue.add(storeCode);
        while (!queue.isEmpty()) {
            String c = queue.poll();
            if (!result.add(c)) continue;
            for (Map.Entry<String, String> e : storeToParent.entrySet()) {
                if (c.equals(e.getValue()) && !result.contains(e.getKey())) {
                    queue.add(e.getKey());
                }
            }
        }
        return result;
    }

    private Set<String> getSnapshotEmpCodes(String storeCode, String contractDateFrom, String contractDateTo) {
        if (!StringUtils.hasText(storeCode) || !StringUtils.hasText(contractDateFrom)) return null;

        String normFrom = contractDateFrom.replace("-", "");
        String normTo = StringUtils.hasText(contractDateTo) ? contractDateTo.replace("-", "") : normFrom;
        if (normFrom.length() < 6 || normTo.length() < 6) return null;

        // 월도 목록 생성 (YYYYMM)
        List<String> months = new ArrayList<>();
        int fromYear = Integer.parseInt(normFrom.substring(0, 4));
        int fromMonth = Integer.parseInt(normFrom.substring(4, 6));
        int toYear = Integer.parseInt(normTo.substring(0, 4));
        int toMonth = Integer.parseInt(normTo.substring(4, 6));
        int cur = fromYear * 100 + fromMonth;
        int end = toYear * 100 + toMonth;
        while (cur <= end) {
            months.add(String.format("%06d", cur));
            int y = cur / 100, m = cur % 100;
            m++;
            if (m > 12) { m = 1; y++; }
            cur = y * 100 + m;
        }

        long snapT0 = System.currentTimeMillis();
        Set<String> allEmployeeCodes = new HashSet<>();
        boolean anySnapshotFound = false;

        // 1단계: 점포 BFS (lazy 캐시 → DB 쿼리 0회)
        Map<String, Map<String, String>> storeCache = ensureClosingStoreCache();
        Set<String> allDescendants = new HashSet<>();
        List<String> activeMonths = new ArrayList<>();
        for (String pm : months) {
            Map<String, String> storeToParent = storeCache.get(pm);
            if (storeToParent == null || storeToParent.isEmpty()) continue;
            activeMonths.add(pm);

            Set<String> descendants = new HashSet<>();
            Deque<String> queue = new ArrayDeque<>();
            queue.add(storeCode);
            while (!queue.isEmpty()) {
                String c = queue.poll();
                if (!descendants.add(c)) continue;
                for (Map.Entry<String, String> entry : storeToParent.entrySet()) {
                    if (c.equals(entry.getValue()) && !descendants.contains(entry.getKey())) {
                        queue.add(entry.getKey());
                    }
                }
            }
            allDescendants.addAll(descendants);
        }

        // 2단계: 사원 스냅샷 DB 쿼리 (월도별)
        if (!allDescendants.isEmpty() && !activeMonths.isEmpty()) {
            for (String pm : activeMonths) {
                List<SyClosingEmployeeMaster> employees =
                        syClosingEmployeeMasterRepository.findByPerformanceMonthAndDirectStoreCodeIn(pm, allDescendants);
                if (!employees.isEmpty()) {
                    anySnapshotFound = true;
                    employees.stream()
                            .filter(e -> !"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn()))
                            .map(SyClosingEmployeeMaster::getEmployeeCode)
                            .forEach(allEmployeeCodes::add);
                }
            }
        }

        log.info("[PERF-SNAP] 캐시BFS+DB사원: {}ms, {}월도, {}점포, 결과 사원 {}명",
                System.currentTimeMillis() - snapT0, activeMonths.size(), allDescendants.size(), allEmployeeCodes.size());

        if (!anySnapshotFound) {
            log.debug("마감 스냅샷 없음 (월도 범위={}~{}), 현재 사원 기준 폴백", months.get(0), months.get(months.size() - 1));
            return null;
        }

        return allEmployeeCodes;
    }

    /**
     * DtoContractMaster 리스트에 사원명, 보험사명, 조직계층을 일괄 설정 (JOIN-like enrichment)
     */
    private void enrichDtoList(List<DtoContractMaster> dtoList, String contractDateFrom) {
        if (dtoList == null || dtoList.isEmpty()) return;

        // 사원코드 수집
        Set<String> employeeCodes = new HashSet<>();
        for (DtoContractMaster dto : dtoList) {
            if (dto.getRecruitEmployeeCode() != null) employeeCodes.add(dto.getRecruitEmployeeCode());
            if (dto.getCollectionEmployeeCode() != null) employeeCodes.add(dto.getCollectionEmployeeCode());
        }

        // 사원명 일괄 조회 (2000개씩 청크 분할 — MSSQL IN절 2100 제한 대응)
        Map<String, String> employeeNameMap = new HashMap<>();
        if (!employeeCodes.isEmpty()) {
            List<String> empCodeList = new ArrayList<>(employeeCodes);
            for (int i = 0; i < empCodeList.size(); i += 2000) {
                List<String> chunk = empCodeList.subList(i, Math.min(i + 2000, empCodeList.size()));
                employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e ->
                        employeeNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
            }
        }

        // 보험사명 조회 (리치_보험사별지급기준 우선)
        Map<String, String> insuranceNameMap = insuranceNameCache;

        // 마감 사원마스터에서 조직계층 조회
        Map<String, SyClosingEmployeeMaster> closingEmployeeMap = new HashMap<>();
        if (StringUtils.hasText(contractDateFrom) && !employeeCodes.isEmpty()) {
            String normDate = contractDateFrom.replace("-", "");
            if (normDate.length() >= 6) {
                String performanceMonth = normDate.substring(0, 6);
                List<String> codeList = new ArrayList<>(employeeCodes);
                int chunkSize = 2000;
                for (int i = 0; i < codeList.size(); i += chunkSize) {
                    List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                    List<SyClosingEmployeeMaster> closingEmployees =
                            syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(performanceMonth, chunk);
                    for (SyClosingEmployeeMaster ce : closingEmployees) {
                        closingEmployeeMap.put(ce.getEmployeeCode(), ce);
                    }
                }
            }
        }

        // 환산P 복원: convertedP1stYear=0(또는 null)인 건 → 계약상태이력에서 최초 정상 이력의 환산P 사용
        // (해약/실효 시 계약마스터의 환산P가 0으로 초기화되지만, MegaNet SP는 이력에서 원래 값을 복원)
        Map<String, ContractStatusHistory> firstHistoryMap = new HashMap<>();
        for (DtoContractMaster dto : dtoList) {
            if (dto.getConvertedP1stYear() != null && dto.getConvertedP1stYear() != 0) continue;
            if (dto.getInsuranceCompanyCode() == null || dto.getPolicyNumber() == null) continue;
            List<ContractStatusHistory> histories = contractStatusHistoryRepository
                    .findByInsuranceCompanyCodeAndPolicyNumber(dto.getInsuranceCompanyCode(), dto.getPolicyNumber());
            // serialNumber 오름차순 정렬 후 convertedP1stYear > 0인 첫 이력 찾기
            histories.stream()
                    .sorted(Comparator.comparingLong(h -> h.getSerialNumber() != null ? h.getSerialNumber() : Long.MAX_VALUE))
                    .filter(h -> h.getConvertedP1stYear() != null && h.getConvertedP1stYear() > 0)
                    .findFirst()
                    .ifPresent(h -> firstHistoryMap.put(
                            dto.getInsuranceCompanyCode() + "|" + dto.getPolicyNumber(), h));
        }

        // DTO enrichment
        for (DtoContractMaster dto : dtoList) {
            dto.setRecruitEmployeeName(employeeNameMap.getOrDefault(dto.getRecruitEmployeeCode(), ""));
            dto.setCollectionEmployeeName(employeeNameMap.getOrDefault(dto.getCollectionEmployeeCode(), ""));

            String iccCode = dto.getInsuranceCompanyCode();
            dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, iccCode));

            // 조직계층 enrichment (모집사원 기준)
            SyClosingEmployeeMaster ce = closingEmployeeMap.get(dto.getRecruitEmployeeCode());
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
                ContractStatusHistory h = firstHistoryMap.get(key);
                if (h != null) {
                    dto.setConvertedP1stYear(h.getConvertedP1stYear());
                    if (dto.getConvertedP2ndYear() == null || dto.getConvertedP2ndYear() == 0) {
                        dto.setConvertedP2ndYear(h.getConvertedP2ndYear());
                    }
                    if (dto.getConvertedP3rdYear() == null || dto.getConvertedP3rdYear() == 0) {
                        dto.setConvertedP3rdYear(h.getConvertedP3rdYear());
                    }
                }
            }
        }
    }

    /**
     * DtoContractMasterGa 리스트에 사원명, 보험사명, 조직계층을 일괄 설정
     */
    private void enrichDtoGaList(List<DtoContractMasterGa> dtoList, String contractDateFrom) {
        if (dtoList == null || dtoList.isEmpty()) return;

        // 사원코드 수집
        Set<String> employeeCodes = new HashSet<>();
        for (DtoContractMasterGa dto : dtoList) {
            if (dto.getRecruitEmployeeCode() != null) employeeCodes.add(dto.getRecruitEmployeeCode());
            if (dto.getCollectionEmployeeCode() != null) employeeCodes.add(dto.getCollectionEmployeeCode());
        }

        // 사원명 일괄 조회 (2000개씩 청크 분할 — MSSQL IN절 2100 제한 대응)
        Map<String, String> employeeNameMap = new HashMap<>();
        if (!employeeCodes.isEmpty()) {
            List<String> empCodeList = new ArrayList<>(employeeCodes);
            for (int i = 0; i < empCodeList.size(); i += 2000) {
                List<String> chunk = empCodeList.subList(i, Math.min(i + 2000, empCodeList.size()));
                employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e ->
                        employeeNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
            }
        }

        // 보험사명 조회 (리치_보험사별지급기준 우선)
        Map<String, String> insuranceNameMap = insuranceNameCache;

        // 마감 사원마스터에서 조직계층 조회
        Map<String, SyClosingEmployeeMaster> closingEmployeeMap = new HashMap<>();
        if (StringUtils.hasText(contractDateFrom) && !employeeCodes.isEmpty()) {
            String normDate = contractDateFrom.replace("-", "");
            if (normDate.length() >= 6) {
                String performanceMonth = normDate.substring(0, 6);
                List<String> codeList = new ArrayList<>(employeeCodes);
                int chunkSize = 2000;
                for (int i = 0; i < codeList.size(); i += chunkSize) {
                    List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                    List<SyClosingEmployeeMaster> closingEmployees =
                            syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(performanceMonth, chunk);
                    for (SyClosingEmployeeMaster ce : closingEmployees) {
                        closingEmployeeMap.put(ce.getEmployeeCode(), ce);
                    }
                }
            }
        }

        // DTO enrichment
        for (DtoContractMasterGa dto : dtoList) {
            dto.setRecruitEmployeeName(employeeNameMap.getOrDefault(dto.getRecruitEmployeeCode(), ""));
            dto.setCollectionEmployeeName(employeeNameMap.getOrDefault(dto.getCollectionEmployeeCode(), ""));

            // GA의 partnerCompany는 보험사코드
            String partnerCode = dto.getPartnerCompany();
            dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, partnerCode));

            // 조직계층 enrichment (모집사원 기준)
            SyClosingEmployeeMaster ce = closingEmployeeMap.get(dto.getRecruitEmployeeCode());
            if (ce != null) {
                dto.setBusinessUnitName(ce.getBusinessUnitName());
                dto.setHeadquartersName(ce.getHeadquartersName());
                dto.setSubBranchName(ce.getSubBranchName());
                dto.setCenterName(ce.getName());
                dto.setTeamName(ce.getTeamName());
            }
        }
    }

    // ===== 임시 디버그 메서드 (분석 ��� 삭제) =====
    public List<Map<String, Object>> debugGetClosingEmployees(String performanceMonth, List<String> employeeCodes) {
        List<Map<String, Object>> result = new ArrayList<>();
        List<SyClosingEmployeeMaster> employees =
                syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(performanceMonth, employeeCodes);

        Set<String> foundCodes = new HashSet<>();
        for (SyClosingEmployeeMaster e : employees) {
            foundCodes.add(e.getEmployeeCode());
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("employeeCode", e.getEmployeeCode());
            m.put("directStoreCode", e.getDirectStoreCode());
            m.put("resignedYn", e.getResignedYn());
            m.put("businessUnitName", e.getBusinessUnitName());
            m.put("headquartersName", e.getHeadquartersName());
            m.put("subBranchName", e.getSubBranchName());
            result.add(m);
        }

        // 스냅샷에 없는 사원 표시
        for (String code : employeeCodes) {
            if (!foundCodes.contains(code)) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("employeeCode", code);
                m.put("status", "NOT_IN_SNAPSHOT");
                result.add(m);
            }
        }
        return result;
    }

    // ========== 보험사명 조회 ���통 ==========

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
                List<Object[]> insuranceNames = contractMasterRepository.findDistinctInsuranceCompanyNames();
                for (Object[] row : insuranceNames) {
                    if (row[0] != null && row[1] != null) {
                        map.put(row[0].toString().trim(), row[1].toString().trim());
                    }
                }
            } catch (Exception e) {
                log.debug("증번관리 보험사명 조회 실패: {}", e.getMessage());
            }
        }
        // 폴백: 증번관리2 테이블
        if (map.isEmpty()) {
            try {
                List<Object[]> names2 = contractMasterRepository.findDistinctInsuranceCompanyNames2();
                for (Object[] row : names2) {
                    if (row[0] != null && row[1] != null) {
                        map.put(row[0].toString().trim(), row[1].toString().trim());
                    }
                }
            } catch (Exception e) {
                log.debug("증번관리2 보험사명 조회 실패: {}", e.getMessage());
            }
        }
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

    private String resolveInsuranceCompanyName(Map<String, String> map, String code) {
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
            List<CommissionShareHolder> shares = commissionShareHolderQueryRepository.findByContractCode(contractCode);
            List<DtoCommissionShareHolder> dtoList = shares.stream()
                    .map(DtoCommissionShareHolder::new)
                    .collect(Collectors.toList());

            // enrichment: 사원명, 보험사명
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = new HashSet<>();
            for (DtoCommissionShareHolder dto : dtoList) {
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
            for (DtoCommissionShareHolder dto : dtoList) {
                dto.setEmployeeName(empNameMap.getOrDefault(dto.getEmployeeCode(), ""));
                dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));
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
            Specification<CollectionInfo> spec = Specification.where(null);
            if (StringUtils.hasText(insuranceCompanyCode)) {
                spec = spec.and((root, query, cb) -> cb.equal(root.get("insuranceCompany"), insuranceCompanyCode));
            }
            if (StringUtils.hasText(policyNumber)) {
                spec = spec.and((root, query, cb) -> cb.equal(root.get("policyNumber"), policyNumber));
            }
            List<CollectionInfo> list = collectionInfoRepository.findAll(spec);

            List<DtoPaymentHistory> dtoList = list.stream()
                    .map(DtoPaymentHistory::new)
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

            // 조직필터 → 사원코드 해석
            final Set<String> orgEmployeeCodes;
            if (!StringUtils.hasText(employeeCode) && StringUtils.hasText(storeCode)) {
                Set<String> descendantCodes = orgFilterService.findDescendantStoreCodes(storeCode);
                long t1 = System.currentTimeMillis();
                log.info("[PERF-SHARE] findDescendantStoreCodes: {}ms, {}개", t1 - t0, descendantCodes.size());

                Set<String> empCodes = new HashSet<>();
                List<String> storeCodes = new ArrayList<>(descendantCodes);
                int chunkSize = 2000;
                for (int i = 0; i < storeCodes.size(); i += chunkSize) {
                    List<String> chunk = storeCodes.subList(i, Math.min(i + chunkSize, storeCodes.size()));
                    Set<String> chunkSet = new HashSet<>(chunk);
                    employeeRepository.findByStoreCodeIn(chunkSet).forEach(e ->
                            empCodes.add(e.getEmployeeCode()));
                    employeeRepository.findByDirectStoreIn(chunkSet).forEach(e ->
                            empCodes.add(e.getEmployeeCode()));
                }
                orgEmployeeCodes = empCodes;
                long t2 = System.currentTimeMillis();
                log.info("[PERF-SHARE] resolveEmpCodes: {}ms, {}명", t2 - t1, orgEmployeeCodes.size());
            } else {
                orgEmployeeCodes = null;
            }

            // QueryDSL 조회 (청크 분할 내부 처리)
            List<CommissionShareHolder> shares = commissionShareHolderQdslRepository.searchAll(
                    employeeCode, orgEmployeeCodes);
            long t3 = System.currentTimeMillis();
            log.info("[PERF-SHARE] QueryDSL searchAll: {}ms, {}건", t3 - t0, shares.size());

            long t4 = System.currentTimeMillis();
            List<DtoCommissionShareHolder> dtoList = shares.stream()
                    .map(DtoCommissionShareHolder::new)
                    .collect(Collectors.toList());

            // enrichment
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = new HashSet<>();
            for (DtoCommissionShareHolder dto : dtoList) {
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
            for (DtoCommissionShareHolder dto : dtoList) {
                dto.setEmployeeName(empNameMap.getOrDefault(dto.getEmployeeCode(), ""));
                dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));
                String directStore = empDirectStoreMap.get(dto.getEmployeeCode());
                if (directStore != null) {
                    dto.setBusinessUnitName(storeNameMap.getOrDefault(directStore, ""));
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
            //   @최종납입월도시작/종료 → contractMonthFrom/To (계약일자 BETWEEN 필터)
            //   @계약자명, @피보험자명 → LIKE 필터
            // 실제 사용하지 않는 파라미터 (주석처리됨):
            //   @계약년월시작/종료 (lastPaymentMonthFrom/To) → 미사용
            //   @시작회차/종료회차 → 미사용
            //   @상품종류 → 미사용
            //   @기준년월, @증권번호 → 미사용
            // collectionStatus = 연체/실효 → VIEW(계약마스터_통계_미유지V)가 getdate() 기준 계산

            // 조직 필터: 현재 Employee 테이블 기준 (사원마스터V INNER JOIN → 직상점포코드 기반)
            // MegaNet: INNER JOIN F_ORG_TopDown(@점포코드) ON 수금_직상점포 = 점포코드
            Set<String> orgEmployeeCodes = null;
            if (StringUtils.hasText(storeCode)) {
                orgEmployeeCodes = getCurrentEmpCodes(storeCode);
            }

            // 수납상태 필터용 기준월도: 현재 월도 (MegaNet은 getdate() 기준 연체/실효 판정)
            java.time.LocalDate now = java.time.LocalDate.now();
            String referenceMonth = String.format("%d%02d", now.getYear(), now.getMonthValue());

            // Specification 구성
            // contractMonthFrom/To → 계약일자 BETWEEN 필터
            // lastPaymentMonthFrom/To → 최종납입월도 BETWEEN 필터 (SAZ 검증 결과 실제 사용됨)
            Specification<ContractMaster> baseSpec = Specification
                    .where(ContractMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                    .and(ContractMasterSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                    .and(ContractMasterSpecification.policyNumberEquals(policyNumber))
                    .and(ContractMasterSpecification.contractDateMonthBetween(contractMonthFrom, contractMonthTo))
                    .and(ContractMasterSpecification.lastPaymentMonthBetween(lastPaymentMonthFrom, lastPaymentMonthTo))
                    .and(ContractMasterSpecification.contractorNameContains(contractorName))
                    .and(ContractMasterSpecification.insuredNameContains(insuredName))
                    .and(ContractMasterSpecification.recruitEmployeeCodeEquals(employeeCode));

            List<ContractMaster> results;
            if (orgEmployeeCodes == null) {
                results = contractMasterRepository.findAll(baseSpec);
            } else if (orgEmployeeCodes.isEmpty()) {
                results = Collections.emptyList();
            } else {
                // 미유지: 수금사원코드만 사용 (모집사원코드 미사용)
                // 계약마스터 대형 테이블 → 500청크가 MSSQL 옵티마이저에 유리
                LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
                List<String> codeList = new ArrayList<>(orgEmployeeCodes);
                int cmChunk = 500;
                for (int i = 0; i < codeList.size(); i += cmChunk) {
                    Set<String> chunk = new HashSet<>(codeList.subList(i, Math.min(i + cmChunk, codeList.size())));
                    contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.collectionEmployeeCodeIn(chunk)))
                            .forEach(c -> merged.put(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
                }
                results = new ArrayList<>(merged.values());
            }

            // 수납상태 계산 + 필터 (MegaNet 계약마스터_통계_미유지V VIEW 로직)
            // computeCollectionStatus() 내부에서 VIEW의 모든 조건 체크:
            //   계약상태=C01, 계약구분 NOT IN (자동차,일반), 납입주기=월납,
            //   계약상세상태 제외 목록, ISDATE 체크, 농협 특별 규칙 등
            // 빈 문자열 반환 시 = VIEW 조건 미충족 → 제외
            final String refMonth = referenceMonth;
            List<DtoOverdueLapsed> dtoList = results.stream()
                    .map(c -> {
                        DtoOverdueLapsed dto = new DtoOverdueLapsed(c);
                        dto.setCollectionStatus(computeCollectionStatus(c, refMonth));
                        return dto;
                    })
                    .filter(dto -> StringUtils.hasText(dto.getCollectionStatus()))
                    .filter(dto -> !StringUtils.hasText(collectionStatus) || collectionStatus.equals(dto.getCollectionStatus()))
                    .collect(Collectors.toList());

            // enrichment
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = new HashSet<>();
            for (DtoOverdueLapsed dto : dtoList) {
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

            // 조직계층 enrichment — 미유지는 현재 담당자 기준이므로 최근 마감 스냅샷 사용
            // 최근 마감 스냅샷 (referenceMonth - 1 month) → 폴백으로 더 이전 월도 시도
            String snapshotMonth;
            {
                int sYear = Integer.parseInt(referenceMonth.substring(0, 4));
                int sMon = Integer.parseInt(referenceMonth.substring(4, 6)) - 1;
                if (sMon < 1) { sMon = 12; sYear--; }
                snapshotMonth = String.format("%d%02d", sYear, sMon);
            }
            Map<String, SyClosingEmployeeMaster> closingEmpMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> codeList2 = new ArrayList<>(empCodes);
                for (int i = 0; i < codeList2.size(); i += 2000) {
                    List<String> chunk = codeList2.subList(i, Math.min(i + 2000, codeList2.size()));
                    syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(snapshotMonth, chunk)
                            .forEach(ce -> closingEmpMap.put(ce.getEmployeeCode(), ce));
                }
                // 스냅샷에 없는 사원은 이전 월도로 폴백
                if (closingEmpMap.isEmpty()) {
                    int sYear = Integer.parseInt(snapshotMonth.substring(0, 4));
                    int sMon = Integer.parseInt(snapshotMonth.substring(4, 6)) - 1;
                    if (sMon < 1) { sMon = 12; sYear--; }
                    String fallbackMonth = String.format("%d%02d", sYear, sMon);
                    for (int i = 0; i < codeList2.size(); i += 2000) {
                        List<String> chunk = codeList2.subList(i, Math.min(i + 2000, codeList2.size()));
                        syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(fallbackMonth, chunk)
                                .forEach(ce -> closingEmpMap.put(ce.getEmployeeCode(), ce));
                    }
                }
            }

            for (DtoOverdueLapsed dto : dtoList) {
                dto.setCollectionEmployeeName(empNameMap.getOrDefault(dto.getCollectionEmployeeCode(), ""));
                dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));
                dto.setContractStatusName(statusNameMap.getOrDefault(dto.getContractStatus(), dto.getContractStatus()));

                // 수금사원코드 기준으로 조직계층 enrichment (최근 마감 스냅샷 우선, Employee 폴백)
                SyClosingEmployeeMaster ce = closingEmpMap.get(dto.getCollectionEmployeeCode());
                if (ce != null) {
                    dto.setCollectionDirectStoreCode(ce.getDirectStoreCode());
                    dto.setBusinessUnitName(ce.getBusinessUnitName());
                    dto.setHeadquartersName(ce.getHeadquartersName());
                    dto.setSubBranchName(ce.getSubBranchName());
                    dto.setCenterName(ce.getName());
                    dto.setTeamName(ce.getTeamName());
                } else {
                    // 스냅샷에 없는 사원은 현재 Employee.directStore 사용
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
     *
     * MegaNet VIEW 조건:
     *   계약상태 = 'C01', 계약구분 NOT IN ('자동차','일반'), 납입주기 = '월납',
     *   ISDATE(최종납입월도+'01')=1, 계약일자 비어있지 않음,
     *   계약상세상태 NOT IN ('05','07','08','09','10','11','14','16','17','18','19','20','21','22')
     *
     * 수납상태 계산 (datediff month 기준):
     *   ISR116/ISR212(농협): gap=3→연체, gap=4→실효예정, gap>4→실효
     *   기타 보험사:        gap=2→연체, gap=3→실효예정, gap>3→실효
     *   그 외: 정상
     *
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
                case "05": case "07": case "08": case "09": case "10":
                case "11": case "14": case "16": case "17": case "18":
                case "19": case "20": case "21": case "22":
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
            Specification<InsuranceProductBGSNameHOSMR> spec = Specification
                    .where(InsuranceProductBGSNameHOSMRSpecification.requestDateBetween(startDate, endDate))
                    .and(InsuranceProductBGSNameHOSMRSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                    .and(InsuranceProductBGSNameHOSMRSpecification.contractorContains(contractorName))
                    .and(InsuranceProductBGSNameHOSMRSpecification.insuranceProductContains(productName))
                    .and(InsuranceProductBGSNameHOSMRSpecification.employeeCodeEquals(employeeCode))
                    .and(InsuranceProductBGSNameHOSMRSpecification.insuranceProductNotNull());

            // 조직 필터 (마감 스냅샷 우선 + 폴백)
            Set<String> orgEmployeeCodes = null;
            if (StringUtils.hasText(storeCode) && !StringUtils.hasText(employeeCode)) {
                orgEmployeeCodes = getSnapshotEmpCodes(storeCode, startDate, endDate);
                if (orgEmployeeCodes == null) {
                    orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
                }
                if (orgEmployeeCodes != null && orgEmployeeCodes.isEmpty()) {
                    response.setResult(true);
                    response.setMessage("조회 성공");
                    response.setContent(Collections.emptyList());
                    response.setTotalElements(0);
                    return response;
                }
            }

            List<InsuranceProductBGSNameHOSMR> results;
            if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                // MSSQL IN절 2100 파라미터 제한 → 2000개씩 청크 분할 후 합집합
                LinkedHashMap<String, InsuranceProductBGSNameHOSMR> merged = new LinkedHashMap<>();
                List<String> codeList = new ArrayList<>(orgEmployeeCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    Set<String> chunk = new HashSet<>(codeList.subList(i, Math.min(i + 2000, codeList.size())));
                    List<InsuranceProductBGSNameHOSMR> chunkResults = insuranceProductComparisonRepository.findAll(
                            spec.and(InsuranceProductBGSNameHOSMRSpecification.employeeCodeIn(chunk)));
                    for (InsuranceProductBGSNameHOSMR r : chunkResults) {
                        merged.put(r.getApplication() + "|" + r.getApplicationSerialNumber(), r);
                    }
                }
                results = new ArrayList<>(merged.values());
            } else {
                results = insuranceProductComparisonRepository.findAll(spec);
            }
            List<DtoInsuranceComparison> dtoList = results.stream()
                    .map(DtoInsuranceComparison::new)
                    .collect(Collectors.toList());

            // enrichment
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = new HashSet<>();
            for (DtoInsuranceComparison dto : dtoList) {
                if (dto.getEmployeeCode() != null) empCodes.add(dto.getEmployeeCode());
                if (dto.getRegisterEmployeeCode() != null) empCodes.add(dto.getRegisterEmployeeCode());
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

            // 마감 스냅샷 조직계층
            Map<String, SyClosingEmployeeMaster> closingEmpMap = new HashMap<>();
            if (StringUtils.hasText(startDate) && !empCodes.isEmpty()) {
                String normDate = startDate.replace("-", "");
                if (normDate.length() >= 6) {
                    String pm = normDate.substring(0, 6);
                    List<String> codeList = new ArrayList<>(empCodes);
                    for (int i = 0; i < codeList.size(); i += 2000) {
                        List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                        syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(pm, chunk)
                                .forEach(ce -> closingEmpMap.put(ce.getEmployeeCode(), ce));
                    }
                }
            }

            for (DtoInsuranceComparison dto : dtoList) {
                dto.setEmployeeName(empNameMap.getOrDefault(dto.getEmployeeCode(), ""));
                dto.setRegisterEmployeeName(empNameMap.getOrDefault(dto.getRegisterEmployeeCode(), ""));
                dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));

                SyClosingEmployeeMaster ce = closingEmpMap.get(dto.getEmployeeCode());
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
            Specification<ContractMasterCollectionTransferHistory> spec = Specification
                    .where(CollectionTransferHistorySpecification.transferDateBetween(transferDateFrom, transferDateTo))
                    .and(CollectionTransferHistorySpecification.reasonContains(transferReason))
                    .and(CollectionTransferHistorySpecification.previousCollectionEmployeeCodeEquals(sentEmployeeCode))
                    .and(CollectionTransferHistorySpecification.currentCollectionEmployeeCodeEquals(receivedEmployeeCode));

            // TODO: 수금이관이력 테이블의 사원코드(000045 형식)가 Employee 테이블(M430045 형식)과 다름
            // MegaNet SP 내부 매핑 로직 파악 후 조직필터 적용 필요
            List<ContractMasterCollectionTransferHistory> results = collectionTransferHistoryRepository.findAll(spec);
            List<DtoCollectionTransfer> dtoList = results.stream()
                    .map(DtoCollectionTransfer::new)
                    .collect(Collectors.toList());

            // enrichment: 계약정보 JOIN
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = new HashSet<>();
            Map<String, ContractMaster> contractMap = new HashMap<>();

            for (DtoCollectionTransfer dto : dtoList) {
                if (dto.getPreviousCollectionEmployeeCode() != null) empCodes.add(dto.getPreviousCollectionEmployeeCode());
                if (dto.getCurrentCollectionEmployeeCode() != null) empCodes.add(dto.getCurrentCollectionEmployeeCode());
                String key = dto.getInsuranceCompanyCode() + "|" + dto.getPolicyNumber();
                if (!contractMap.containsKey(key)) {
                    contractMasterRepository.findById(new ContractMaster.Id(dto.getInsuranceCompanyCode(), dto.getPolicyNumber()))
                            .ifPresent(cm -> contractMap.put(key, cm));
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

            for (DtoCollectionTransfer dto : dtoList) {
                dto.setPreviousCollectionEmployeeName(empNameMap.getOrDefault(dto.getPreviousCollectionEmployeeCode(), ""));
                dto.setCurrentCollectionEmployeeName(empNameMap.getOrDefault(dto.getCurrentCollectionEmployeeCode(), ""));
                dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));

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
            String calculationMonth, String insuranceCompanyCode,
            String employmentStatus, String personnelAttentionStatus, String searchCriteria) {

        ResponseRetentionRatePage response = new ResponseRetentionRatePage();
        try {
            long t0 = System.currentTimeMillis();
            if (!StringUtils.hasText(calculationMonth)) {
                response.setResult(false);
                response.setMessage("산출년월은 필수입니다.");
                return response;
            }

            // 조직 필터: 마감 스냅샷 우선 (calculationMonth = performanceMonth), 폴백은 현재 사원 기준
            Set<String> orgEmployeeCodes = null;
            if (StringUtils.hasText(storeCode)) {
                // 마감 스냅샷에서 해당 월도의 점포 계층 + 사원코드 조회
                List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.findByPerformanceMonth(calculationMonth);
                if (!closingStores.isEmpty()) {
                    // 점포 맵 구성 (useYn="F" 제외)
                    Map<String, String> storeToParent = new HashMap<>();
                    for (SyClosingStoreMaster s : closingStores) {
                        if (!"F".equals(s.getUseYn())) {
                            storeToParent.put(s.getStoreCode(), s.getDirectStoreCode());
                        }
                    }
                    // BFS로 하위 점포 코드 조회
                    Set<String> descendants = new HashSet<>();
                    Deque<String> queue = new ArrayDeque<>();
                    queue.add(storeCode);
                    while (!queue.isEmpty()) {
                        String c = queue.poll();
                        if (!descendants.add(c)) continue;
                        for (Map.Entry<String, String> entry : storeToParent.entrySet()) {
                            if (c.equals(entry.getValue()) && !descendants.contains(entry.getKey())) {
                                queue.add(entry.getKey());
                            }
                        }
                    }
                    // 마감 사원마스터에서 해당 점포 소속 사원코드 조회
                    orgEmployeeCodes = new HashSet<>();
                    List<SyClosingEmployeeMaster> closingEmployees =
                            syClosingEmployeeMasterRepository.findByPerformanceMonthAndDirectStoreCodeIn(calculationMonth, descendants);
                    closingEmployees.stream()
                            .filter(e -> !"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn()))
                            .map(SyClosingEmployeeMaster::getEmployeeCode)
                            .forEach(orgEmployeeCodes::add);
                    log.debug("유지율 마감 스냅샷 월도={}: 사원 {} 명", calculationMonth, orgEmployeeCodes.size());
                } else {
                    // 폴백: 현재 사원 기준 (storeCode + directStore 양쪽)
                    Set<String> descendantCodes = orgFilterService.findDescendantStoreCodes(storeCode);
                    Set<String> fallbackCodes = new HashSet<>();
                    List<String> storeCodesList = new ArrayList<>(descendantCodes);
                    int orgChunkSize = 500;
                    for (int i = 0; i < storeCodesList.size(); i += orgChunkSize) {
                        List<String> chunk = storeCodesList.subList(i, Math.min(i + orgChunkSize, storeCodesList.size()));
                        Set<String> chunkSet = new HashSet<>(chunk);
                        employeeRepository.findByStoreCodeIn(chunkSet).forEach(e ->
                                fallbackCodes.add(e.getEmployeeCode()));
                        employeeRepository.findByDirectStoreIn(chunkSet).forEach(e ->
                                fallbackCodes.add(e.getEmployeeCode()));
                    }
                    orgEmployeeCodes = fallbackCodes;
                }
            }
            long t1 = System.currentTimeMillis();
            log.info("[PERF-RR] orgFilter: {}ms, {}명", t1 - t0, orgEmployeeCodes != null ? orgEmployeeCodes.size() : 0);

            // 유지율 03 조회 — 월별 캐시 사용 (유지율 테이블은 월별 스냅샷, 변경 불가)
            Map<String, List<ContractMaintenanceRate03InsuranceCompanyBy>> cache = getRetentionRate03Cache(calculationMonth);
            List<ContractMaintenanceRate03InsuranceCompanyBy> rateList;
            if (StringUtils.hasText(employeeCode)) {
                rateList = new ArrayList<>(cache.getOrDefault(employeeCode, Collections.emptyList()));
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = rateList.stream()
                            .filter(r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode()))
                            .collect(Collectors.toList());
                }
            } else if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                rateList = new ArrayList<>();
                for (String code : orgEmployeeCodes) {
                    List<ContractMaintenanceRate03InsuranceCompanyBy> empRates = cache.get(code);
                    if (empRates != null) rateList.addAll(empRates);
                }
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = rateList.stream()
                            .filter(r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode()))
                            .collect(Collectors.toList());
                }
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

            List<DtoRetentionRate> dtoList = rateList.stream()
                    .map(DtoRetentionRate::new)
                    .collect(Collectors.toList());

            // enrichment: 사원정보 + 보험사명
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = dtoList.stream()
                    .map(DtoRetentionRate::getRecruitEmployeeCode)
                    .filter(Objects::nonNull)
                    .collect(Collectors.toSet());

            Map<String, Employee> empMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> codeList = new ArrayList<>(empCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                    employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e ->
                            empMap.put(e.getEmployeeCode(), e));
                }
            }
            long t3 = System.currentTimeMillis();
            log.info("[PERF-RR] empMap enrichment: {}ms, {}명", t3 - t2, empMap.size());

            // 마감 스냅샷 조직계층
            Map<String, SyClosingEmployeeMaster> closingEmpMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> codeList = new ArrayList<>(empCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                    syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(calculationMonth, chunk)
                            .forEach(ce -> closingEmpMap.put(ce.getEmployeeCode(), ce));
                }
            }
            long t4 = System.currentTimeMillis();
            log.info("[PERF-RR] closingEmpMap enrichment: {}ms, {}명", t4 - t3, closingEmpMap.size());

            // 사원명 필터
            Iterator<DtoRetentionRate> it = dtoList.iterator();
            while (it.hasNext()) {
                DtoRetentionRate dto = it.next();
                Employee emp = empMap.get(dto.getRecruitEmployeeCode());
                dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));

                if (emp != null) {
                    dto.setRecruitEmployeeName(emp.getEmployeeName());
                    dto.setHireDate(emp.getJoinDate());
                    dto.setResignDate(emp.getResignDate());

                    // 퇴직일 필터: 산출년월 이전 또는 산출년월 중 퇴직한 사원 제외
                    if (StringUtils.hasText(emp.getResignDate())) {
                        String rd = emp.getResignDate().replace("-", "");
                        String rdMonth = rd.length() >= 6 ? rd.substring(0, 6) : rd;
                        if (rdMonth.compareTo(calculationMonth) <= 0) {
                            it.remove();
                            continue;
                        }
                    }

                    // 재직구분 필터
                    if (StringUtils.hasText(employmentStatus) && !employmentStatus.equals(emp.getEmploymentType())) {
                        it.remove();
                        continue;
                    }

                    // 사원명 필터
                    if (StringUtils.hasText(employeeName) && (emp.getEmployeeName() == null || !emp.getEmployeeName().contains(employeeName))) {
                        it.remove();
                        continue;
                    }
                }

                SyClosingEmployeeMaster ce = closingEmpMap.get(dto.getRecruitEmployeeCode());
                if (ce != null) {
                    dto.setPositionName(ce.getColUnnamed());
                    dto.setBusinessUnitName(ce.getBusinessUnitName());
                    dto.setHeadquartersName(ce.getHeadquartersName());
                    dto.setSubBranchName(ce.getSubBranchName());
                    dto.setCenterName(ce.getName());
                    dto.setTeamName(ce.getTeamName());
                }
            }

            // 유지율 구분별 계약기간 조회
            List<ContractMaintenanceRateTypeByContractGG> termList = maintenanceRateTypeRepository.findByColUnnamed(calculationMonth);
            long t5 = System.currentTimeMillis();
            log.info("[PERF-RR] filter+term조회: {}ms", t5 - t4);
            log.info("[PERF-RR] 전체: {}ms, {}건", t5 - t0, dtoList.size());
            List<DtoRetentionRateTerm> termDtoList = termList.stream()
                    .map(DtoRetentionRateTerm::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTermContent(termDtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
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
            String calculationMonth, String insuranceCompanyCode,
            String employmentStatus, String personnelAttentionStatus, String searchCriteria) {

        ResponseRetentionRatePage response = new ResponseRetentionRatePage();
        try {
            if (!StringUtils.hasText(calculationMonth)) {
                response.setResult(false);
                response.setMessage("산출년월은 필수입니다.");
                return response;
            }

            // 조직 필터: 마감 스냅샷 우선, 폴백은 현재 사원 기준 (유지율(확정)과 동일 로직)
            Set<String> orgEmployeeCodes = null;
            if (StringUtils.hasText(storeCode)) {
                List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.findByPerformanceMonth(calculationMonth);
                if (!closingStores.isEmpty()) {
                    Map<String, String> storeToParent = new HashMap<>();
                    for (SyClosingStoreMaster s : closingStores) {
                        if (!"F".equals(s.getUseYn())) {
                            storeToParent.put(s.getStoreCode(), s.getDirectStoreCode());
                        }
                    }
                    Set<String> descendants = new HashSet<>();
                    Deque<String> queue = new ArrayDeque<>();
                    queue.add(storeCode);
                    while (!queue.isEmpty()) {
                        String c = queue.poll();
                        if (!descendants.add(c)) continue;
                        for (Map.Entry<String, String> entry : storeToParent.entrySet()) {
                            if (c.equals(entry.getValue()) && !descendants.contains(entry.getKey())) {
                                queue.add(entry.getKey());
                            }
                        }
                    }
                    orgEmployeeCodes = new HashSet<>();
                    List<SyClosingEmployeeMaster> closingEmployees =
                            syClosingEmployeeMasterRepository.findByPerformanceMonthAndDirectStoreCodeIn(calculationMonth, descendants);
                    closingEmployees.stream()
                            .filter(e -> !"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn()))
                            .map(SyClosingEmployeeMaster::getEmployeeCode)
                            .forEach(orgEmployeeCodes::add);
                    log.debug("유지율(고액) 마감 스냅샷 월도={}: 사원 {} 명", calculationMonth, orgEmployeeCodes.size());
                } else {
                    Set<String> descendantCodes = orgFilterService.findDescendantStoreCodes(storeCode);
                    Set<String> fallbackCodes = new HashSet<>();
                    List<String> storeCodesList = new ArrayList<>(descendantCodes);
                    for (int i = 0; i < storeCodesList.size(); i += 2000) {
                        List<String> chunk = storeCodesList.subList(i, Math.min(i + 2000, storeCodesList.size()));
                        Set<String> chunkSet = new HashSet<>(chunk);
                        employeeRepository.findByStoreCodeIn(chunkSet).forEach(e ->
                                fallbackCodes.add(e.getEmployeeCode()));
                        employeeRepository.findByDirectStoreIn(chunkSet).forEach(e ->
                                fallbackCodes.add(e.getEmployeeCode()));
                    }
                    orgEmployeeCodes = fallbackCodes;
                }
            }

            // 고액계약 유지율 03 조회 — 월별 캐시 사용
            Map<String, List<ContractMaintenanceRate03InsuranceCompanyByGOContract>> goCache = getRetentionRate03GOCache(calculationMonth);
            List<ContractMaintenanceRate03InsuranceCompanyByGOContract> rateList;
            if (StringUtils.hasText(employeeCode)) {
                rateList = new ArrayList<>(goCache.getOrDefault(employeeCode, Collections.emptyList()));
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = rateList.stream()
                            .filter(r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode()))
                            .collect(Collectors.toList());
                }
            } else if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                rateList = new ArrayList<>();
                for (String code : orgEmployeeCodes) {
                    List<ContractMaintenanceRate03InsuranceCompanyByGOContract> empRates = goCache.get(code);
                    if (empRates != null) rateList.addAll(empRates);
                }
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = rateList.stream()
                            .filter(r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode()))
                            .collect(Collectors.toList());
                }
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

            List<DtoRetentionRate> dtoList = rateList.stream()
                    .map(DtoRetentionRate::new)
                    .collect(Collectors.toList());

            // enrichment: 사원정보 + 보험사명 (유지율(확정)과 동일)
            Map<String, String> insuranceNameMap = insuranceNameCache;
            Set<String> empCodes = dtoList.stream()
                    .map(DtoRetentionRate::getRecruitEmployeeCode)
                    .filter(Objects::nonNull)
                    .collect(Collectors.toSet());

            Map<String, Employee> empMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> codeList = new ArrayList<>(empCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                    employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e ->
                            empMap.put(e.getEmployeeCode(), e));
                }
            }

            Map<String, SyClosingEmployeeMaster> closingEmpMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> codeList = new ArrayList<>(empCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                    syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(calculationMonth, chunk)
                            .forEach(ce -> closingEmpMap.put(ce.getEmployeeCode(), ce));
                }
            }

            Iterator<DtoRetentionRate> it = dtoList.iterator();
            while (it.hasNext()) {
                DtoRetentionRate dto = it.next();
                Employee emp = empMap.get(dto.getRecruitEmployeeCode());
                dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));

                if (emp != null) {
                    dto.setRecruitEmployeeName(emp.getEmployeeName());
                    dto.setHireDate(emp.getJoinDate());
                    dto.setResignDate(emp.getResignDate());

                    if (StringUtils.hasText(emp.getResignDate())) {
                        String rd = emp.getResignDate().replace("-", "");
                        String rdMonth = rd.length() >= 6 ? rd.substring(0, 6) : rd;
                        if (rdMonth.compareTo(calculationMonth) <= 0) {
                            it.remove();
                            continue;
                        }
                    }

                    if (StringUtils.hasText(employmentStatus) && !employmentStatus.equals(emp.getEmploymentType())) {
                        it.remove();
                        continue;
                    }

                    if (StringUtils.hasText(employeeName) && (emp.getEmployeeName() == null || !emp.getEmployeeName().contains(employeeName))) {
                        it.remove();
                        continue;
                    }
                }

                SyClosingEmployeeMaster ce = closingEmpMap.get(dto.getRecruitEmployeeCode());
                if (ce != null) {
                    dto.setPositionName(ce.getColUnnamed());
                    dto.setBusinessUnitName(ce.getBusinessUnitName());
                    dto.setHeadquartersName(ce.getHeadquartersName());
                    dto.setSubBranchName(ce.getSubBranchName());
                    dto.setCenterName(ce.getName());
                    dto.setTeamName(ce.getTeamName());
                }
            }

            List<ContractMaintenanceRateTypeByContractGG> termList = maintenanceRateTypeRepository.findByColUnnamed(calculationMonth);
            List<DtoRetentionRateTerm> termDtoList = termList.stream()
                    .map(DtoRetentionRateTerm::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTermContent(termDtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("유지율(고액) FP별 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }
}
