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
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.common.repository.CommonCodeRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.common.domain.entity.CommonCode;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterRepository;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ContractService {

    /** 보험사명 캐시 (서버 시작 시 1회 로드) */
    private volatile Map<String, String> insuranceNameCache;


    private final ContractMasterRepository contractMasterRepository;
    private final ContractMasterGaRepository contractMasterGaRepository;
    private final ContractStatusHistoryRepository contractStatusHistoryRepository;
    private final ContractMasterEndorsementRepository contractMasterEndorsementRepository;
    private final CollectionInfoRepository collectionInfoRepository;
    private final CommissionShareHolderQueryRepository commissionShareHolderQueryRepository;
    private final ContractMasterCollectionTransferHistoryRepository collectionTransferHistoryRepository;
    private final ContractMaintenanceRate03Repository maintenanceRate03Repository;
    private final ContractMaintenanceRate03GOContractRepository maintenanceRate03GOContractRepository;
    private final ContractMaintenanceRateTypeByContractGGRepository maintenanceRateTypeRepository;
    private final InsuranceProductComparisonRepository insuranceProductComparisonRepository;
    private final EmployeeRepository employeeRepository;
    /** 조직 필터 공통 서비스 — 사용법은 OrgFilterService 인터페이스 Javadoc 참고 */
    private final OrgFilterService orgFilterService;
    private final CommonCodeRepository commonCodeRepository;
    private final RichInsuranceCompanyByPaymentStandardRepository richInsuranceCompanyRepository;
    private final SyClosingStoreMasterRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

    /**
     * 계약마스터 목록 조회 (다중 필터)
     * WHERE IN 청크 방식: 사원코드를 2000개씩 분할하여 DB에서 직접 필터링.
     * managementMode: "1"=수금사원 기준(기본), "2"=모집사원 기준, null→"1"
     */
    public List<ContractMaster> searchContractsAll(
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
            String managementMode) {

        // MegaNet 기본값: 수금사원(1)
        if (managementMode == null) {
            managementMode = "1";
        }

        // 1. 조직 소속 사원코드 조회 (마감 스냅샷 + 현재 Employee 합집합)
        Set<String> orgEmployeeCodes = resolveEmployeeCodesByClosingSnapshotRange(storeCode, contractDateFrom, contractDateTo);
        Set<String> currentOrgCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
        if (orgEmployeeCodes != null && currentOrgCodes != null) {
            orgEmployeeCodes.addAll(currentOrgCodes);
        } else if (orgEmployeeCodes == null) {
            orgEmployeeCodes = currentOrgCodes;
        }

        // 2. 기본 Specification 구성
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
                .and(ContractMasterSpecification.excludeUnresolvedPending());

        // 3. 조직필터 없으면 전체 반환
        if (orgEmployeeCodes == null) {
            return contractMasterRepository.findAll(baseSpec);
        }

        // 4. 사원코드를 2000개씩 청크 분할하여 WHERE IN으로 DB 조회
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        int chunkSize = 2000;
        Map<String, ContractMaster> resultMap = new LinkedHashMap<>();
        final String mode = managementMode;

        for (int i = 0; i < codeList.size(); i += chunkSize) {
            List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));

            if ("1".equals(mode)) {
                // 수금사원 기준
                Specification<ContractMaster> spec = baseSpec
                        .and(ContractMasterSpecification.collectionEmployeeCodeIn(chunk));
                contractMasterRepository.findAll(spec).forEach(c ->
                        resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            } else if ("2".equals(mode)) {
                // 모집사원 기준
                Specification<ContractMaster> spec = baseSpec
                        .and(ContractMasterSpecification.recruitEmployeeCodeIn(chunk));
                contractMasterRepository.findAll(spec).forEach(c ->
                        resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            } else {
                // 양쪽 OR
                Specification<ContractMaster> specRecruit = baseSpec
                        .and(ContractMasterSpecification.recruitEmployeeCodeIn(chunk));
                contractMasterRepository.findAll(specRecruit).forEach(c ->
                        resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));

                Specification<ContractMaster> specCollection = baseSpec
                        .and(ContractMasterSpecification.collectionEmployeeCodeIn(chunk));
                contractMasterRepository.findAll(specCollection).forEach(c ->
                        resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
        }

        return new ArrayList<>(resultMap.values());
    }

    /**
     * 계약마스터_GA 목록 조회 (다중 필터)
     * WHERE IN 청크 방식: 사원코드를 2000개씩 분할하여 DB에서 직접 필터링.
     * managementMode: "1"=수금사원 기준(기본), "2"=모집사원 기준, null→"1"
     */
    public List<ContractMasterGa> searchContractsGaAll(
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
            String managementMode) {

        // MegaNet 기본값: 수금사원(1)
        if (managementMode == null) {
            managementMode = "1";
        }

        // 1. 조직 소속 사원코드 조회 (마감 스냅샷 + 현재 Employee 합집합)
        Set<String> orgEmployeeCodes = resolveEmployeeCodesByClosingSnapshotRange(storeCode, contractDateFrom, contractDateTo);
        Set<String> currentOrgCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
        if (orgEmployeeCodes != null && currentOrgCodes != null) {
            orgEmployeeCodes.addAll(currentOrgCodes);
        } else if (orgEmployeeCodes == null) {
            orgEmployeeCodes = currentOrgCodes;
        }

        // 2. 기본 Specification 구성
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

        // 3. 조직필터 없으면 전체 반환
        if (orgEmployeeCodes == null) {
            return contractMasterGaRepository.findAll(baseSpec);
        }

        // 4. 사원코드를 2000개씩 청크 분할하여 WHERE IN으로 DB 조회
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        int chunkSize = 2000;
        Map<Integer, ContractMasterGa> resultMap = new LinkedHashMap<>();
        final String mode = managementMode;

        for (int i = 0; i < codeList.size(); i += chunkSize) {
            List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));

            if ("1".equals(mode)) {
                Specification<ContractMasterGa> spec = baseSpec
                        .and(ContractMasterGaSpecification.collectionEmployeeCodeIn(chunk));
                contractMasterGaRepository.findAll(spec).forEach(c ->
                        resultMap.putIfAbsent(c.getContractCode(), c));
            } else if ("2".equals(mode)) {
                Specification<ContractMasterGa> spec = baseSpec
                        .and(ContractMasterGaSpecification.recruitEmployeeCodeIn(chunk));
                contractMasterGaRepository.findAll(spec).forEach(c ->
                        resultMap.putIfAbsent(c.getContractCode(), c));
            } else {
                Specification<ContractMasterGa> specRecruit = baseSpec
                        .and(ContractMasterGaSpecification.recruitEmployeeCodeIn(chunk));
                contractMasterGaRepository.findAll(specRecruit).forEach(c ->
                        resultMap.putIfAbsent(c.getContractCode(), c));

                Specification<ContractMasterGa> specCollection = baseSpec
                        .and(ContractMasterGaSpecification.collectionEmployeeCodeIn(chunk));
                contractMasterGaRepository.findAll(specCollection).forEach(c ->
                        resultMap.putIfAbsent(c.getContractCode(), c));
            }
        }

        return new ArrayList<>(resultMap.values());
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
            String insuranceCompanyCode,      // 보험사코드
            String policyNumber,              // 증권번호
            String contractDateFrom,          // 계약일자 시작 (YYYYMMDD)
            String contractDateTo,            // 계약일자 종료 (YYYYMMDD)
            String contractStatus,            // 계약상태 (유지/실효/해약 등)
            String contractorName,            // 계약자명
            String insuredName,               // 피보험자명
            String recruitEmployeeCode,       // 모집사원코드
            String collectionEmployeeCode,    // 수금사원코드
            String contractType,              // 계약구분 (신규/부활 등)
            String insuranceTypeCode,         // 보종코드 (생보/손보/GA 등)
            String productGroup,              // 상품군
            String storeCode,                 // 점포코드 (조직필터)
            String collectionStatus,          // 수금상태
            String contractTransferType,      // 계약이관구분
            String managementMode,            // 관리형태
            Pageable pageable) {

        ResponseContractMasterPage response = new ResponseContractMasterPage();
        try {
            // 0. 조직 사원코드를 한번만 조회하여 두 메서드에 공유
            String effectiveMode = managementMode != null ? managementMode : "1";
            Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode, contractDateFrom, contractDateTo);

            // 1. ContractMaster 조회
            List<ContractMaster> allResults = searchContractsAllWithCodes(
                    insuranceCompanyCode, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractorName, insuredName,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productGroup,
                    collectionStatus, contractTransferType,
                    effectiveMode, orgEmployeeCodes);

            // 2. GA 조회
            List<ContractMasterGa> gaResults = searchContractsGaAllWithCodes(
                    insuranceCompanyCode, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractorName, insuredName,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productGroup,
                    null, effectiveMode, orgEmployeeCodes);

            // 3. DTO 변환 + UNION 합침 (ContractMaster 우선, composite key로 중복 제거)
            LinkedHashMap<String, DtoContractMaster> merged = new LinkedHashMap<>();
            for (ContractMaster cm : allResults) {
                merged.put(cm.getInsuranceCompanyCode() + "|" + cm.getPolicyNumber(), new DtoContractMaster(cm));
            }
            for (ContractMasterGa ga : gaResults) {
                String key = ga.getPartnerCompany() + "|" + ga.getPolicyNumber();
                merged.putIfAbsent(key, new DtoContractMaster(ga));
            }
            // 4. 원수사 미응답 건 제외 (GA 테이블에는 계약상태_원수사 컬럼 없으므로 머지 후 DTO 레벨 필터)
            // - 계약상세상태=01(미결) + 원수사 빈값 → 제외
            // - 계약상세상태=06(반송) + 원수사 빈값 → 제외
            List<DtoContractMaster> dtoList = merged.values().stream()
                    .filter(dto -> {
                        String ds = dto.getContractDetailStatus();
                        String si = dto.getContractStatusInsurer();
                        String trimDs = ds != null ? ds.trim() : null;
                        boolean emptyInsurer = si == null || si.trim().isEmpty();
                        if (emptyInsurer && ("01".equals(trimDs) || "06".equals(trimDs))) {
                            return false;
                        }
                        return true;
                    })
                    .collect(Collectors.toList());

            enrichDtoList(dtoList, contractDateFrom);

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
            Pageable pageable) {

        ResponseContractMasterGaPage response = new ResponseContractMasterGaPage();
        try {
            List<ContractMasterGa> allResults = searchContractsGaAll(
                    partnerCompany, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractor, insured,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productCategory,
                    storeCode, paymentMethod, managementMode);

            List<DtoContractMasterGa> dtoList = allResults.stream()
                    .map(DtoContractMasterGa::new)
                    .collect(Collectors.toList());

            enrichDtoGaList(dtoList, contractDateFrom);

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
     * 조직 사원코드 조회 (마감 스냅샷 + 현재 Employee 합집합).
     * searchContractsResponse에서 한번만 호출하여 ContractMaster/GA 양쪽에 공유.
     */
    private Set<String> resolveOrgEmployeeCodes(String storeCode, String contractDateFrom, String contractDateTo) {
        Set<String> orgEmployeeCodes = resolveEmployeeCodesByClosingSnapshotRange(storeCode, contractDateFrom, contractDateTo);
        Set<String> currentOrgCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
        if (orgEmployeeCodes != null && currentOrgCodes != null) {
            orgEmployeeCodes.addAll(currentOrgCodes);
        } else if (orgEmployeeCodes == null) {
            orgEmployeeCodes = currentOrgCodes;
        }
        return orgEmployeeCodes;
    }

    /**
     * 계약마스터 조회 (사원코드 Set을 외부에서 받아 사용)
     */
    private List<ContractMaster> searchContractsAllWithCodes(
            String insuranceCompanyCode, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractorName, String insuredName,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productGroup,
            String collectionStatus, String contractTransferType,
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
                .and(ContractMasterSpecification.excludeUnresolvedPending());

        if (orgEmployeeCodes == null) {
            return contractMasterRepository.findAll(baseSpec);
        }

        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        int chunkSize = 2000;
        Map<String, ContractMaster> resultMap = new LinkedHashMap<>();

        for (int i = 0; i < codeList.size(); i += chunkSize) {
            List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
            if ("1".equals(managementMode)) {
                contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            } else if ("2".equals(managementMode)) {
                contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            } else {
                contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
                contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
        }
        return new ArrayList<>(resultMap.values());
    }

    /**
     * 계약마스터_GA 조회 (사원코드 Set을 외부에서 받아 사용)
     */
    private List<ContractMasterGa> searchContractsGaAllWithCodes(
            String partnerCompany, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractor, String insured,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productCategory,
            String paymentMethod, String managementMode, Set<String> orgEmployeeCodes) {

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

        if (orgEmployeeCodes == null) {
            return contractMasterGaRepository.findAll(baseSpec);
        }

        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        int chunkSize = 2000;
        Map<Integer, ContractMasterGa> resultMap = new LinkedHashMap<>();

        for (int i = 0; i < codeList.size(); i += chunkSize) {
            List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
            if ("1".equals(managementMode)) {
                contractMasterGaRepository.findAll(baseSpec.and(ContractMasterGaSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getContractCode(), c));
            } else if ("2".equals(managementMode)) {
                contractMasterGaRepository.findAll(baseSpec.and(ContractMasterGaSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getContractCode(), c));
            } else {
                contractMasterGaRepository.findAll(baseSpec.and(ContractMasterGaSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getContractCode(), c));
                contractMasterGaRepository.findAll(baseSpec.and(ContractMasterGaSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getContractCode(), c));
            }
        }
        return new ArrayList<>(resultMap.values());
    }

    /**
     * 날짜 범위에 포함되는 모든 월도의 마감 스냅샷에서 사원코드 합집합 조회.
     * 예: 20260101~20260331 → 202601, 202602, 202603 각각의 스냅샷에서 사원코드를 모아 합침.
     * 어떤 월도든 하나라도 스냅샷이 있으면 그 결과를 사용하고, 전혀 없으면 null 반환 (폴백).
     */
    private Set<String> resolveEmployeeCodesByClosingSnapshotRange(String storeCode, String contractDateFrom, String contractDateTo) {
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

        Set<String> allEmployeeCodes = new HashSet<>();
        boolean anySnapshotFound = false;

        for (String performanceMonth : months) {
            List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.findByPerformanceMonth(performanceMonth);
            if (closingStores.isEmpty()) continue;

            // 점포 맵 구성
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

            if (descendants.isEmpty()) continue;

            List<SyClosingEmployeeMaster> employees =
                    syClosingEmployeeMasterRepository.findByPerformanceMonthAndDirectStoreCodeIn(performanceMonth, descendants);

            if (!employees.isEmpty()) {
                anySnapshotFound = true;
                employees.stream()
                        .filter(e -> !"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn()))
                        .map(SyClosingEmployeeMaster::getEmployeeCode)
                        .forEach(allEmployeeCodes::add);
                log.debug("마감 스냅샷 월도={}: 사원 추가, 누적 {} 명", performanceMonth, allEmployeeCodes.size());
            }
        }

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

        // 사원명 일괄 조회 (2100 IN절 제한 대응 - 청크 분할)
        Map<String, String> employeeNameMap = new HashMap<>();
        if (!employeeCodes.isEmpty()) {
            List<String> empCodeList = new ArrayList<>(employeeCodes);
            int chunkSize = 2000;
            for (int i = 0; i < empCodeList.size(); i += chunkSize) {
                List<String> chunk = empCodeList.subList(i, Math.min(i + chunkSize, empCodeList.size()));
                employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk))
                        .forEach(e -> employeeNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
            }
        }

        // 보험사명 조회 (리치_보험사별지급기준 우선)
        Map<String, String> insuranceNameMap = loadInsuranceNameMap();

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

        // 사원명 일괄 조회 (2100 IN절 제한 대응 - 청크 분할)
        Map<String, String> employeeNameMap = new HashMap<>();
        if (!employeeCodes.isEmpty()) {
            List<String> empCodeList = new ArrayList<>(employeeCodes);
            int chunkSize = 2000;
            for (int i = 0; i < empCodeList.size(); i += chunkSize) {
                List<String> chunk = empCodeList.subList(i, Math.min(i + chunkSize, empCodeList.size()));
                employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk))
                        .forEach(e -> employeeNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
            }
        }

        // 보험사명 조회 (리치_보험사별지급기준 우선)
        Map<String, String> insuranceNameMap = loadInsuranceNameMap();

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

    @PostConstruct
    void initInsuranceNameCache() {
        Map<String, String> map = new HashMap<>();
        try {
            richInsuranceCompanyRepository.findDistinctInsuranceCodeAndName()
                    .forEach(row -> { if (row[0] != null && row[1] != null) map.put(row[0].toString().trim(), row[1].toString().trim()); });
        } catch (Exception e) {
            log.warn("보험사명 캐시 - 리치 테이블 실패: {}", e.getMessage());
        }
        if (map.isEmpty()) {
            try {
                contractMasterRepository.findDistinctInsuranceCompanyNames()
                        .forEach(row -> { if (row[0] != null && row[1] != null) map.put(row[0].toString().trim(), row[1].toString().trim()); });
            } catch (Exception e) {
                log.warn("보험사명 캐시 - 증번관리 실패: {}", e.getMessage());
            }
        }
        if (map.isEmpty()) {
            try {
                contractMasterRepository.findDistinctInsuranceCompanyNames2()
                        .forEach(row -> { if (row[0] != null && row[1] != null) map.put(row[0].toString().trim(), row[1].toString().trim()); });
            } catch (Exception e) {
                log.warn("보험사명 캐시 - 증번관리2 실패: {}", e.getMessage());
            }
        }
        insuranceNameCache = Collections.unmodifiableMap(map);
        log.info("보험사명 캐시 초기화 완료: {}건", map.size());
    }

    private Map<String, String> loadInsuranceNameMap() {
        return insuranceNameCache;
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
            Map<String, String> insuranceNameMap = loadInsuranceNameMap();
            Set<String> empCodes = new HashSet<>();
            for (DtoCommissionShareHolder dto : dtoList) {
                if (dto.getEmployeeCode() != null) empCodes.add(dto.getEmployeeCode());
            }
            Map<String, String> empNameMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                employeeRepository.findByEmployeeCodeIn(empCodes).forEach(e ->
                        empNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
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
            List<CommissionShareHolder> shares;
            if (StringUtils.hasText(employeeCode)) {
                shares = commissionShareHolderQueryRepository.findByEmployeeCode(employeeCode);
            } else if (StringUtils.hasText(storeCode)) {
                // storeCode + directStore 양쪽으로 사원코드 해석
                // (storeCode가 빈 문자열이고 directStore만 설정된 사원 포함)
                Set<String> descendantCodes = orgFilterService.findDescendantStoreCodes(storeCode);
                Set<String> orgEmployeeCodes = new HashSet<>();
                List<String> storeCodes = new ArrayList<>(descendantCodes);
                int chunkSize = 2000;
                for (int i = 0; i < storeCodes.size(); i += chunkSize) {
                    List<String> chunk = storeCodes.subList(i, Math.min(i + chunkSize, storeCodes.size()));
                    Set<String> chunkSet = new HashSet<>(chunk);
                    employeeRepository.findByStoreCodeIn(chunkSet).forEach(e ->
                            orgEmployeeCodes.add(e.getEmployeeCode()));
                    employeeRepository.findByDirectStoreIn(chunkSet).forEach(e ->
                            orgEmployeeCodes.add(e.getEmployeeCode()));
                }

                if (!orgEmployeeCodes.isEmpty()) {
                    shares = new ArrayList<>();
                    List<String> codeList = new ArrayList<>(orgEmployeeCodes);
                    for (int i = 0; i < codeList.size(); i += chunkSize) {
                        List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                        shares.addAll(commissionShareHolderQueryRepository.findByEmployeeCodeIn(new HashSet<>(chunk)));
                    }
                } else {
                    shares = Collections.emptyList();
                }
            } else {
                shares = Collections.emptyList();
            }

            List<DtoCommissionShareHolder> dtoList = shares.stream()
                    .map(DtoCommissionShareHolder::new)
                    .collect(Collectors.toList());

            // enrichment
            Map<String, String> insuranceNameMap = loadInsuranceNameMap();
            Set<String> empCodes = new HashSet<>();
            for (DtoCommissionShareHolder dto : dtoList) {
                if (dto.getEmployeeCode() != null) empCodes.add(dto.getEmployeeCode());
                if (dto.getRegistrar() != null) empCodes.add(dto.getRegistrar());
            }
            Map<String, String> empNameMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> codeList = new ArrayList<>(empCodes);
                int chunkSize = 2000;
                for (int i = 0; i < codeList.size(); i += chunkSize) {
                    List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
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
            // ─── Fiddler 파라미터 매핑 ───
            // contractMonthFrom/To (계약년월) = 계약일자 YYYYMM 범위
            // lastPaymentMonthFrom/To (최종납입월도) = 최종납입월도 범위 필터
            // collectionStatus (수납상태) = 연체/실효 → 계산값 (DB에 저장 안됨)

            // 조직 필터: 미유지는 현재 수금사원 기준 (스냅샷이 아닌 현재 Employee 테이블)
            // MegaNet도 현재 담당 수금사원 기준으로 조직 필터 적용
            // storeCode + directStore 양쪽으로 사원코드 해석 (storeCode 빈값+directStore만 있는 사원 포함)
            Set<String> orgEmployeeCodes = null;
            if (StringUtils.hasText(storeCode)) {
                Set<String> descendantCodes = orgFilterService.findDescendantStoreCodes(storeCode);
                Set<String> empCodes = new HashSet<>();
                List<String> storeCodes = new ArrayList<>(descendantCodes);
                int storeChunk = 2000;
                for (int si = 0; si < storeCodes.size(); si += storeChunk) {
                    Set<String> chunk = new HashSet<>(storeCodes.subList(si, Math.min(si + storeChunk, storeCodes.size())));
                    employeeRepository.findByStoreCodeIn(chunk).forEach(e -> empCodes.add(e.getEmployeeCode()));
                    employeeRepository.findByDirectStoreIn(chunk).forEach(e -> empCodes.add(e.getEmployeeCode()));
                }
                orgEmployeeCodes = empCodes;
            }

            // 수납상태 필터용 기준월도: 현재 월도 (MegaNet은 현시점 기준 연체/실효 판정)
            // contractMonthFrom/To는 조직 스냅샷 + 계약일자 필터용이며, 연체 판정 기준이 아님
            java.time.LocalDate now = java.time.LocalDate.now();
            String referenceMonth = String.format("%d%02d", now.getYear(), now.getMonthValue());

            // Specification 구성
            // contractMonthFrom/To → 계약일자 YYYYMM 범위 필터 (계약년월)
            // lastPaymentMonthFrom/To → 최종납입월도 범위 필터
            // collectionStatus → DB Status 필드가 비어있으므로 spec에서 제외 (후처리)
            Specification<ContractMaster> baseSpec = Specification
                    .where(ContractMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                    .and(ContractMasterSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                    .and(ContractMasterSpecification.policyNumberEquals(policyNumber))
                    .and(ContractMasterSpecification.contractDateMonthBetween(contractMonthFrom, contractMonthTo))
                    .and(ContractMasterSpecification.lastPaymentMonthBetween(lastPaymentMonthFrom, lastPaymentMonthTo))
                    .and(ContractMasterSpecification.contractorNameContains(contractorName))
                    .and(ContractMasterSpecification.insuredNameContains(insuredName))
                    .and(ContractMasterSpecification.recruitEmployeeCodeEquals(employeeCode))
                    .and(ContractMasterSpecification.lastPaymentInstallmentBetween(installmentFrom, installmentTo))
                    .and(ContractMasterSpecification.productGroupContains(productCategory));

            List<ContractMaster> results;
            if (orgEmployeeCodes == null) {
                results = contractMasterRepository.findAll(baseSpec);
            } else if (orgEmployeeCodes.isEmpty()) {
                results = Collections.emptyList();
            } else {
                // 미유지는 수금사원코드 기준만 사용 (MegaNet Fiddler 응답에 모집사원코드 컬럼 없음)
                LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
                List<String> codeList = new ArrayList<>(orgEmployeeCodes);
                int chunkSize = 2000;
                for (int i = 0; i < codeList.size(); i += chunkSize) {
                    Set<String> chunk = new HashSet<>(codeList.subList(i, Math.min(i + chunkSize, codeList.size())));
                    contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.collectionEmployeeCodeIn(chunk)))
                            .forEach(c -> merged.put(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
                }
                results = new ArrayList<>(merged.values());
            }

            // 수납상태 계산 + 필터
            final String refMonth = referenceMonth;
            List<DtoOverdueLapsed> dtoList = results.stream()
                    .map(c -> {
                        DtoOverdueLapsed dto = new DtoOverdueLapsed(c);
                        dto.setCollectionStatus(computeCollectionStatus(c, refMonth));
                        return dto;
                    })
                    .filter(dto -> !StringUtils.hasText(collectionStatus) || collectionStatus.equals(dto.getCollectionStatus()))
                    .collect(Collectors.toList());

            // enrichment
            Map<String, String> insuranceNameMap = loadInsuranceNameMap();
            Set<String> empCodes = new HashSet<>();
            for (DtoOverdueLapsed dto : dtoList) {
                if (dto.getCollectionEmployeeCode() != null) empCodes.add(dto.getCollectionEmployeeCode());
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

            // 계약상태명 매핑 (MegaNet 표준 코드)
            Map<String, String> statusNameMap = loadContractStatusNameMap();

            // 마감 스냅샷 조직계층 — 수금사원코드 기준
            String snapshotMonth = null;
            if (StringUtils.hasText(contractMonthFrom)) {
                String norm = contractMonthFrom.replace("-", "");
                if (norm.length() >= 6) snapshotMonth = norm.substring(0, 6);
            }
            Map<String, SyClosingEmployeeMaster> closingEmpMap = new HashMap<>();
            if (snapshotMonth != null && !empCodes.isEmpty()) {
                List<String> codeList2 = new ArrayList<>(empCodes);
                for (int i = 0; i < codeList2.size(); i += 2000) {
                    List<String> chunk = codeList2.subList(i, Math.min(i + 2000, codeList2.size()));
                    syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(snapshotMonth, chunk)
                            .forEach(ce -> closingEmpMap.put(ce.getEmployeeCode(), ce));
                }
            }

            for (DtoOverdueLapsed dto : dtoList) {
                dto.setCollectionEmployeeName(empNameMap.getOrDefault(dto.getCollectionEmployeeCode(), ""));
                dto.setInsuranceCompanyName(resolveInsuranceCompanyName(insuranceNameMap, dto.getInsuranceCompanyCode()));
                dto.setContractStatusName(statusNameMap.getOrDefault(dto.getContractStatus(), dto.getContractStatus()));

                // 수금사원코드 기준으로 조직계층 enrichment
                SyClosingEmployeeMaster ce = closingEmpMap.get(dto.getCollectionEmployeeCode());
                if (ce != null) {
                    dto.setCollectionDirectStoreCode(ce.getDirectStoreCode());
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
            log.error("미유지(연체/실효) 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 수납상태 계산 — MegaNet SQL 프로시저가 내부에서 계산하는 로직 재현
     * 연체: 계약상태=C01(정상) AND 최종납입월도 < 기준월도
     * 실효: 계약상태가 실효 관련 코드 (C08 등)
     */
    private String computeCollectionStatus(ContractMaster c, String referenceMonth) {
        String contractStatus = c.getContractStatus();
        // 실효 관련 계약상태 코드
        if ("C08".equals(contractStatus) || "C06".equals(contractStatus) || "C07".equals(contractStatus)) {
            return "실효";
        }
        // 정상(C01) 계약 중 납입이 뒤처진 경우 → 연체
        if ("C01".equals(contractStatus) && StringUtils.hasText(referenceMonth) && StringUtils.hasText(c.getLastPaymentMonth())) {
            String lpm = c.getLastPaymentMonth().replace("-", "");
            if (lpm.length() >= 6) {
                lpm = lpm.substring(0, 6);
            }
            if (lpm.compareTo(referenceMonth) < 0) {
                return "연체";
            }
        }
        return "";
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
                    .and(InsuranceProductBGSNameHOSMRSpecification.insuranceProductNotNull()); // MegaNet: 보험상품=NULL 제외

            // 조직 필터 (마감 스냅샷 우선 + 폴백)
            Set<String> orgEmployeeCodes = null;
            if (StringUtils.hasText(storeCode) && !StringUtils.hasText(employeeCode)) {
                orgEmployeeCodes = resolveEmployeeCodesByClosingSnapshotRange(storeCode, startDate, endDate);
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
            Map<String, String> insuranceNameMap = loadInsuranceNameMap();
            Set<String> empCodes = new HashSet<>();
            for (DtoInsuranceComparison dto : dtoList) {
                if (dto.getEmployeeCode() != null) empCodes.add(dto.getEmployeeCode());
                if (dto.getRegisterEmployeeCode() != null) empCodes.add(dto.getRegisterEmployeeCode());
            }
            Map<String, String> empNameMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                employeeRepository.findByEmployeeCodeIn(empCodes).forEach(e ->
                        empNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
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
            String transferType, String transferReason) {

        ResponseCollectionTransferPage response = new ResponseCollectionTransferPage();
        try {
            Specification<ContractMasterCollectionTransferHistory> spec = Specification
                    .where(CollectionTransferHistorySpecification.transferDateBetween(transferDateFrom, transferDateTo))
                    .and(CollectionTransferHistorySpecification.categoryEquals(transferType))
                    .and(CollectionTransferHistorySpecification.reasonContains(transferReason))
                    .and(CollectionTransferHistorySpecification.previousCollectionEmployeeCodeEquals(sentEmployeeCode))
                    .and(CollectionTransferHistorySpecification.currentCollectionEmployeeCodeEquals(receivedEmployeeCode));

            // 조직 필터 (MSSQL 2100 파라미터 제한 대응)
            Set<String> orgEmployeeCodes = null;
            if (StringUtils.hasText(storeCode)) {
                orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
                if (orgEmployeeCodes != null && orgEmployeeCodes.isEmpty()) {
                    response.setResult(true);
                    response.setMessage("조회 성공");
                    response.setContent(Collections.emptyList());
                    response.setTotalElements(0);
                    return response;
                }
            }

            List<ContractMasterCollectionTransferHistory> results;
            if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                // 2000개씩 청크 분할하여 이전/최종 수금사원코드 OR 쿼리
                LinkedHashMap<String, ContractMasterCollectionTransferHistory> merged = new LinkedHashMap<>();
                List<String> codeList = new ArrayList<>(orgEmployeeCodes);
                int chunkSize = 2000;
                for (int i = 0; i < codeList.size(); i += chunkSize) {
                    Set<String> chunk = new HashSet<>(codeList.subList(i, Math.min(i + chunkSize, codeList.size())));
                    collectionTransferHistoryRepository.findAll(
                            spec.and(CollectionTransferHistorySpecification.previousCollectionEmployeeCodeIn(chunk))
                    ).forEach(h -> merged.put(h.getInsuranceCompanyCode() + "|" + h.getPolicyNumber() + "|" + h.getSerialNumber(), h));
                    collectionTransferHistoryRepository.findAll(
                            spec.and(CollectionTransferHistorySpecification.currentCollectionEmployeeCodeIn(chunk))
                    ).forEach(h -> merged.putIfAbsent(h.getInsuranceCompanyCode() + "|" + h.getPolicyNumber() + "|" + h.getSerialNumber(), h));
                }
                results = new ArrayList<>(merged.values());
            } else {
                results = collectionTransferHistoryRepository.findAll(spec);
            }
            List<DtoCollectionTransfer> dtoList = results.stream()
                    .map(DtoCollectionTransfer::new)
                    .collect(Collectors.toList());

            // enrichment: 계약정보 JOIN
            Map<String, String> insuranceNameMap = loadInsuranceNameMap();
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
                employeeRepository.findByEmployeeCodeIn(empCodes).forEach(e ->
                        empNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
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
            String employmentStatus) {

        ResponseRetentionRatePage response = new ResponseRetentionRatePage();
        try {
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
                    int orgChunkSize = 2000;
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

            // 유지율 03 조회
            List<ContractMaintenanceRate03InsuranceCompanyBy> rateList;
            if (StringUtils.hasText(employeeCode)) {
                // 사원코드 직접 지정
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = maintenanceRate03Repository.findByColUnnamedAndInsuranceCompanyCode(calculationMonth, insuranceCompanyCode);
                    rateList = rateList.stream().filter(r -> employeeCode.equals(r.getRecruitEmployeeCode())).collect(Collectors.toList());
                } else {
                    rateList = maintenanceRate03Repository.findByColUnnamed(calculationMonth);
                    rateList = rateList.stream().filter(r -> employeeCode.equals(r.getRecruitEmployeeCode())).collect(Collectors.toList());
                }
            } else if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                rateList = new ArrayList<>();
                List<String> codeList = new ArrayList<>(orgEmployeeCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    Set<String> chunk = new HashSet<>(codeList.subList(i, Math.min(i + 2000, codeList.size())));
                    rateList.addAll(maintenanceRate03Repository.findByColUnnamedAndRecruitEmployeeCodeIn(calculationMonth, chunk));
                }
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = rateList.stream()
                            .filter(r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode()))
                            .collect(Collectors.toList());
                }
            } else if (orgEmployeeCodes != null) {
                rateList = Collections.emptyList();
            } else {
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = maintenanceRate03Repository.findByColUnnamedAndInsuranceCompanyCode(calculationMonth, insuranceCompanyCode);
                } else {
                    rateList = maintenanceRate03Repository.findByColUnnamed(calculationMonth);
                }
            }

            List<DtoRetentionRate> dtoList = rateList.stream()
                    .map(DtoRetentionRate::new)
                    .collect(Collectors.toList());

            // enrichment: 사원정보 + 보험사명
            Map<String, String> insuranceNameMap = loadInsuranceNameMap();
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
            String employmentStatus) {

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

            // 고액계약 유지율 03 조회
            List<ContractMaintenanceRate03InsuranceCompanyByGOContract> rateList;
            if (StringUtils.hasText(employeeCode)) {
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = maintenanceRate03GOContractRepository.findByColUnnamedAndInsuranceCompanyCode(calculationMonth, insuranceCompanyCode);
                    rateList = rateList.stream().filter(r -> employeeCode.equals(r.getRecruitEmployeeCode())).collect(Collectors.toList());
                } else {
                    rateList = maintenanceRate03GOContractRepository.findByColUnnamed(calculationMonth);
                    rateList = rateList.stream().filter(r -> employeeCode.equals(r.getRecruitEmployeeCode())).collect(Collectors.toList());
                }
            } else if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                rateList = new ArrayList<>();
                List<String> codeList = new ArrayList<>(orgEmployeeCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    Set<String> chunk = new HashSet<>(codeList.subList(i, Math.min(i + 2000, codeList.size())));
                    rateList.addAll(maintenanceRate03GOContractRepository.findByColUnnamedAndRecruitEmployeeCodeIn(calculationMonth, chunk));
                }
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = rateList.stream()
                            .filter(r -> insuranceCompanyCode.equals(r.getInsuranceCompanyCode()))
                            .collect(Collectors.toList());
                }
            } else if (orgEmployeeCodes != null) {
                rateList = Collections.emptyList();
            } else {
                if (StringUtils.hasText(insuranceCompanyCode)) {
                    rateList = maintenanceRate03GOContractRepository.findByColUnnamedAndInsuranceCompanyCode(calculationMonth, insuranceCompanyCode);
                } else {
                    rateList = maintenanceRate03GOContractRepository.findByColUnnamed(calculationMonth);
                }
            }

            List<DtoRetentionRate> dtoList = rateList.stream()
                    .map(DtoRetentionRate::new)
                    .collect(Collectors.toList());

            // enrichment: 사원정보 + 보험사명 (유지율(확정)과 동일)
            Map<String, String> insuranceNameMap = loadInsuranceNameMap();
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
