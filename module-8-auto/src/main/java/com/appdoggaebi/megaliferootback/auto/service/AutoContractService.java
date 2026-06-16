package com.appdoggaebi.megaliferootback.auto.service;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractView;
import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoPaymentEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoCollection;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMasterPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractViewPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsementPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoPaymentEndorsementPage;
import com.appdoggaebi.megaliferootback.auto.repository.AutoCollectionQdslRepository;
import com.appdoggaebi.megaliferootback.auto.repository.AutoContractMasterQdslRepository;
import com.appdoggaebi.megaliferootback.auto.repository.AutoEndorsementQdslRepository;
import com.appdoggaebi.megaliferootback.common.constants.InsuranceConstants;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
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
public class AutoContractService {

    private final AutoContractMasterQdslRepository autoContractMasterRepository;
    private final AutoEndorsementQdslRepository autoEndorsementRepository;
    private final AutoCollectionQdslRepository autoCollectionRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 자동차 계약 목록 조회 (필터 조건 적용)
     */
    public List<AutoContractMaster> findContracts(String organizationCode,
                                                   String contractDateFrom,
                                                   String contractDateTo,
                                                   String insuranceCompanyCode,
                                                   String contractStatus,
                                                   String contractorName,
                                                   String insuredName) {
        // 조직필터 → 사원코드 집합 (인메모리 캐시, 퇴직자 포함)
        Set<String> empCodes = getOrgEmpCodes(organizationCode);
        return autoContractMasterRepository.search(
                null, contractDateFrom, contractDateTo,
                insuranceCompanyCode, contractStatus,
                contractorName, insuredName,
                null, null, null, null,
                empCodes, null);
    }

    /**
     * 자동차 계약 상세 조회
     */
    public Optional<AutoContractMaster> findContractById(Long contractNumber) {
        return autoContractMasterRepository.findById(contractNumber);
    }

    /**
     * 자동차 계약 등록
     */
    @Transactional
    public AutoContractMaster registerContract(AutoContractMaster contract) {
        return autoContractMasterRepository.save(contract);
    }

    /**
     * 만기 목록 조회 (보험종료일자 범위)
     */
    public List<AutoContractMaster> findExpiryContracts(String endDateFrom, String endDateTo) {
        return autoContractMasterRepository.searchByInsuranceEndDate(endDateFrom, endDateTo);
    }

    /**
     * 배서 목록 조회 (계약번호별)
     */
    public List<AutoEndorsement> findEndorsements(Long contractNumber) {
        return autoEndorsementRepository.findByContractNumber(contractNumber);
    }

    /**
     * 배서 등록
     */
    @Transactional
    public AutoEndorsement registerEndorsement(AutoEndorsement endorsement) {
        return autoEndorsementRepository.save(endorsement);
    }

    /**
     * 자동차 계약 목록 조회 (Response)
     */
    public ResponseAutoContractMasterPage findContractsResponse(String organizationCode,
                                                                 String contractDateFrom,
                                                                 String contractDateTo,
                                                                 String insuranceCompanyCode,
                                                                 String contractStatus,
                                                                 String contractorName,
                                                                 String insuredName) {
        ResponseAutoContractMasterPage response = new ResponseAutoContractMasterPage();
        try {
            List<AutoContractMaster> list = findContracts(organizationCode, contractDateFrom, contractDateTo,
                    insuranceCompanyCode, contractStatus, contractorName, insuredName);
            List<DtoAutoContractMaster> dtoList = list.stream().map(DtoAutoContractMaster::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 자동차 계약 상세 조회 (Response)
     */
    public ResponseAutoContractMaster findContractByIdResponse(Long contractNumber) {
        ResponseAutoContractMaster response = new ResponseAutoContractMaster();
        try {
            Optional<AutoContractMaster> optional = findContractById(contractNumber);
            if (optional.isPresent()) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new DtoAutoContractMaster(optional.get()));
            } else {
                response.setResult(false);
                response.setMessage("해당 계약을 찾을 수 없습니다.");
                response.setContent(null);
            }
        } catch (Exception e) {
            log.error("계약 상세 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }

    /**
     * 자동차 계약 등록 (Response)
     */
    @Transactional
    public ResponseAutoContractMaster registerContractResponse(AutoContractMaster contract) {
        ResponseAutoContractMaster response = new ResponseAutoContractMaster();
        try {
            AutoContractMaster saved = autoContractMasterRepository.save(contract);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoAutoContractMaster(saved));
        } catch (Exception e) {
            log.error("계약 등록 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }

    /**
     * 만기 목록 조회 (Response)
     */
    public ResponseAutoContractMasterPage findExpiryContractsResponse(String endDateFrom, String endDateTo) {
        ResponseAutoContractMasterPage response = new ResponseAutoContractMasterPage();
        try {
            List<AutoContractMaster> list = findExpiryContracts(endDateFrom, endDateTo);
            List<DtoAutoContractMaster> dtoList = list.stream().map(DtoAutoContractMaster::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("만기 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 배서 전체 목록 조회 (필터 조건 적용)
     */
    public ResponseAutoEndorsementPage findAllEndorsementsResponse(
            String insuranceCompanyCode, String endorsementType,
            String dateFrom, String dateTo, String contractor) {
        ResponseAutoEndorsementPage response = new ResponseAutoEndorsementPage();
        try {
            List<AutoEndorsement> list = autoEndorsementRepository.search(insuranceCompanyCode, endorsementType, dateFrom, dateTo);
            List<DtoAutoEndorsement> dtoList = list.stream().map(DtoAutoEndorsement::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("배서 전체 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 배서 목록 조회 (Response)
     */
    public ResponseAutoEndorsementPage findEndorsementsResponse(Long contractNumber) {
        ResponseAutoEndorsementPage response = new ResponseAutoEndorsementPage();
        try {
            List<AutoEndorsement> list = findEndorsements(contractNumber);
            List<DtoAutoEndorsement> dtoList = list.stream().map(DtoAutoEndorsement::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("배서 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 배서 등록 (Response)
     */
    @Transactional
    public ResponseAutoEndorsement registerEndorsementResponse(AutoEndorsement endorsement) {
        ResponseAutoEndorsement response = new ResponseAutoEndorsement();
        try {
            AutoEndorsement saved = autoEndorsementRepository.save(endorsement);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoAutoEndorsement(saved));
        } catch (Exception e) {
            log.error("배서 등록 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }

    // ══════════════════════════════════════════════════════════
    // QueryDSL + Java enrichment (기존 native SQL JOIN 대체)
    // ══════════════════════════════════════════════════════════

    /**
     * 자동차 계약 목록 조회 (사원명/점포명 enrichment 포함)
     */
    @SuppressWarnings("unchecked")
    public ResponseAutoContractViewPage findContractViewsResponse(
            String organizationCode,
            String dateType,
            String contractDateFrom, String contractDateTo,
            String insuranceCompanyCode, String contractStatus,
            String contractorName, String insuredName,
            String vehicleNumber, String vehicleCategory,
            String insuranceType, Long contractNumber,
            String employeeType) {

        ResponseAutoContractViewPage response = new ResponseAutoContractViewPage();
        try {
            // 1) 조직필터 → 사원코드 집합 (인메모리 캐시, 퇴직자 포함)
            Set<String> orgEmpCodes = getOrgEmpCodes(organizationCode);

            // 2) QueryDSL 검색 (employeeType에 따라 수금/설계/양쪽 DB 레벨 필터)
            List<AutoContractMaster> entities = autoContractMasterRepository.search(
                    dateType, contractDateFrom, contractDateTo,
                    insuranceCompanyCode, contractStatus,
                    contractorName, insuredName,
                    vehicleNumber, vehicleCategory,
                    insuranceType, contractNumber,
                    orgEmpCodes, employeeType);

            // 3) 보험사명/보험종목 매핑 (공통 상수)
            Map<String, String> insurerNameMap = InsuranceConstants.INSURANCE_COMPANY_NAME_MAP;
            Map<String, String> insuranceTypeMap = InsuranceConstants.AUTO_INSURANCE_TYPE_MAP;

            // 4) DTO 변환 + enrichment (인메모리 캐시)
            List<DtoAutoContractView> dtoList = entities.stream().map(e -> {
                DtoAutoContractView dto = DtoAutoContractView.fromEntity(e);

                // 보험사명
                dto.setInsuranceCompanyName(insurerNameMap.getOrDefault(e.getInsuranceCompanyCode(), e.getInsuranceCompanyCode()));

                // 보험종목명
                dto.setInsuranceTypeName(insuranceTypeMap.getOrDefault(e.getInsurance(), e.getInsurance()));

                // 구분: MegaNet SP는 자동차 계약에서 항상 "신계약" 반환
                dto.setCategory("신계약");

                // 수금사원 enrichment + 조직계층 (인메모리 캐시)
                String collCode = e.getCollectionEmployeeCode();
                SyClosingEmployeeMaster closingColl = closingDataCacheService.getEmployee(collCode);
                if (closingColl != null) {
                    dto.setCollectionEmployeeName(closingColl.getEmployeeName());
                    dto.setBusinessUnitName(closingColl.getBusinessUnitName());
                    dto.setHeadquartersName(closingColl.getHeadquartersName());
                    dto.setBranchName(closingColl.getSubBranchName());
                    dto.setCenterName(closingColl.getName());
                    dto.setTeamName(closingColl.getTeamName());
                }

                // 설계사원 enrichment (MegaNet 동일: 설계사원코드 비어있으면 수금사원코드로 대체)
                String desCode = e.getDesignEmployeeCode();
                if (desCode == null || desCode.isBlank()) {
                    desCode = collCode;
                    dto.setDesignEmployeeCode(desCode);
                }
                SyClosingEmployeeMaster closingDes = closingDataCacheService.getEmployee(desCode);
                if (closingDes != null) {
                    dto.setDesignEmployeeName(closingDes.getEmployeeName());
                }

                return dto;
            }).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약 목록 조회(VIEW) 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 수납/배서현황 통합 조회
     * MegaNet select_carSUAndBS_split.jsp 재현:
     * - 자동차_수납 + 자동차_배서 UNION (영수일자 범위)
     * - 자동차_계약마스터 JOIN (계약정보 enrichment)
     * - 조직필터 (수금사원코드 기준)
     * - 보험사 필터
     * - 수납/배서구분 필터
     */
    public ResponseAutoPaymentEndorsementPage findPaymentEndorsementsResponse(
            String storeCode, String dateFrom, String dateTo,
            String insuranceCompanyCode, String paymentType,
            String employeeType) {

        ResponseAutoPaymentEndorsementPage response = new ResponseAutoPaymentEndorsementPage();
        try {
            // 1) 조직필터 → 사원코드 집합
            Set<String> orgEmpCodes = getOrgEmpCodes(storeCode);

            // 2) 수납 조회 (영수일자 범위)
            List<AutoCollection> collections = autoCollectionRepository.searchByDateRange(dateFrom, dateTo);

            // 3) 배서 조회 (영수일자 범위)
            List<AutoEndorsement> endorsements = autoEndorsementRepository.search(
                    null, null, dateFrom, dateTo);

            // 4) 관련 계약번호 수집 → 계약마스터 일괄 조회
            Set<Long> allContractNumbers = new HashSet<>();
            collections.forEach(c -> allContractNumbers.add(c.getContractNumber()));
            endorsements.forEach(e -> allContractNumbers.add(e.getContractNumber()));

            Map<Long, AutoContractMaster> contractMap = autoContractMasterRepository.findByContractNumbers(allContractNumbers);

            // 5) 매핑 상수
            Map<String, String> insurerNameMap = InsuranceConstants.INSURANCE_COMPANY_NAME_MAP;
            Map<String, String> insuranceTypeMap = InsuranceConstants.AUTO_INSURANCE_TYPE_MAP;

            // 6) 수납 → DTO 변환
            List<DtoAutoPaymentEndorsement> dtoList = new ArrayList<>();

            if (!"배서".equals(paymentType)) {
                for (AutoCollection coll : collections) {
                    AutoContractMaster contract = contractMap.get(coll.getContractNumber());
                    if (contract == null) continue;

                    // 보험사 필터
                    if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()
                            && !insuranceCompanyCode.equals(contract.getInsuranceCompanyCode())) {
                        continue;
                    }

                    // 조직 필터 (employeeType에 따라 수금/설계/양쪽)
                    if (orgEmpCodes != null && !orgEmpCodes.isEmpty()) {
                        if (!matchesEmployeeType(contract, orgEmpCodes, employeeType)) continue;
                    }

                    DtoAutoPaymentEndorsement dto = new DtoAutoPaymentEndorsement();
                    dto.setPaymentType("수납");
                    dto.setContractNumber(coll.getContractNumber());
                    dto.setReceiptDate(coll.getDateValue());
                    dto.setInstallment(coll.getInstallment());
                    dto.setPremium(coll.getPremium());
                    dto.setReceiptCategory(coll.getCollectionCategory());

                    enrichFromContract(dto, contract, insurerNameMap, insuranceTypeMap);
                    dtoList.add(dto);
                }
            }

            // 7) 배서 → DTO 변환
            if (!"수납".equals(paymentType)) {
                for (AutoEndorsement endo : endorsements) {
                    AutoContractMaster contract = contractMap.get(endo.getContractNumber());
                    if (contract == null) continue;

                    // 보험사 필터
                    if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()
                            && !insuranceCompanyCode.equals(contract.getInsuranceCompanyCode())) {
                        continue;
                    }

                    // 조직 필터 (employeeType에 따라 수금/설계/양쪽)
                    if (orgEmpCodes != null && !orgEmpCodes.isEmpty()) {
                        if (!matchesEmployeeType(contract, orgEmpCodes, employeeType)) continue;
                    }

                    DtoAutoPaymentEndorsement dto = new DtoAutoPaymentEndorsement();
                    dto.setPaymentType("배서");
                    dto.setContractNumber(endo.getContractNumber());
                    dto.setReceiptDate(endo.getDateValue());
                    dto.setPremium(endo.getPremium());
                    dto.setEndorsementCategory(endo.getEndorsementType());
                    dto.setPolicyNumber(endo.getPolicyNumber());

                    enrichFromContract(dto, contract, insurerNameMap, insuranceTypeMap);
                    dtoList.add(dto);
                }
            }

            // 8) 영수일자 내림차순 정렬
            dtoList.sort((a, b) -> {
                String da = a.getReceiptDate() != null ? a.getReceiptDate() : "";
                String db = b.getReceiptDate() != null ? b.getReceiptDate() : "";
                return db.compareTo(da);
            });

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("수납/배서현황 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 계약마스터 정보를 수납/배서 DTO에 enrichment
     */
    private void enrichFromContract(DtoAutoPaymentEndorsement dto, AutoContractMaster contract,
                                     Map<String, String> insurerNameMap, Map<String, String> insuranceTypeMap) {
        dto.setVehicleNumber(contract.getVehicleNumber());
        dto.setInsuredName(contract.getInsuredName());
        dto.setInsuranceCompanyCode(contract.getInsuranceCompanyCode());
        dto.setInsuranceCompanyName(insurerNameMap.getOrDefault(contract.getInsuranceCompanyCode(), contract.getInsuranceCompanyCode()));
        dto.setInsuranceType(insuranceTypeMap.getOrDefault(contract.getInsurance(), contract.getInsurance()));
        dto.setContractorName(contract.getContractorName());
        // 수납의 policyNumber는 계약마스터에서 (배서는 자체 policyNumber 우선)
        if (dto.getPolicyNumber() == null || dto.getPolicyNumber().isBlank()) {
            dto.setPolicyNumber(contract.getPolicyNumber());
        }
        dto.setContractDate(contract.getContractDate());
        dto.setInsuranceStartDate(contract.getInsuranceStartDate());
        dto.setInsuranceEndDate(contract.getInsuranceEndDate());
        dto.setObjectCategory(contract.getObjectCategory());

        // 수금사원 enrichment + 조직계층
        String collCode = contract.getCollectionEmployeeCode();
        dto.setCollectionEmployeeCode(collCode);
        SyClosingEmployeeMaster closingColl = closingDataCacheService.getEmployee(collCode);
        if (closingColl != null) {
            dto.setCollectionEmployeeName(closingColl.getEmployeeName());
            dto.setBusinessUnitName(closingColl.getBusinessUnitName());
            dto.setHeadquartersName(closingColl.getHeadquartersName());
            dto.setBranchName(closingColl.getSubBranchName());
            dto.setCenterName(closingColl.getName());
            dto.setTeamName(closingColl.getTeamName());
        }

        // 설계사원 enrichment
        String desCode = contract.getDesignEmployeeCode();
        if (desCode == null || desCode.isBlank()) {
            desCode = collCode;
        }
        dto.setDesignEmployeeCode(desCode);
        SyClosingEmployeeMaster closingDes = closingDataCacheService.getEmployee(desCode);
        if (closingDes != null) {
            dto.setDesignEmployeeName(closingDes.getEmployeeName());
        }
    }

    /**
     * employeeType에 따라 수금사원/설계사원/양쪽으로 조직 매칭
     * - "collection" → 수금사원코드만 체크
     * - "design" → 설계사원코드만 체크
     * - null/빈값 → 수금사원코드 기준 (기존 동작)
     */
    private boolean matchesEmployeeType(AutoContractMaster contract, Set<String> orgEmpCodes, String employeeType) {
        if ("design".equals(employeeType)) {
            String desEmp = contract.getDesignEmployeeCode();
            return desEmp != null && orgEmpCodes.contains(desEmp);
        }
        // "collection" 또는 기본: 수금사원코드 기준
        String collEmp = contract.getCollectionEmployeeCode();
        return collEmp != null && orgEmpCodes.contains(collEmp);
    }

    /**
     * 조직필터 → 인메모리 캐시 기준 (퇴직자 포함)
     * 자동차 계약은 퇴직자 포함 전체가 필요 (퇴직자 제외 시 건수 부족)
     */
    private Set<String> getOrgEmpCodes(String storeCode) {
        storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
        if (storeCode == null || storeCode.isEmpty()) return null;
        try {
            return closingDataCacheService.getOrgEmployeeCodes(storeCode, true);
        } catch (Exception e) {
            log.error("getOrgEmpCodes 실패, 폴백(전체): {}", e.getMessage());
            return null;
        }
    }
}
