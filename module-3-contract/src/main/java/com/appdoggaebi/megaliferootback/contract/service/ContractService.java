package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterEndorsement;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractStatusHistory;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterEndorsement;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import com.appdoggaebi.megaliferootback.contract.domain.response.*;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterEndorsementRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterGaRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractStatusHistoryRepository;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractMasterGaSpecification;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractMasterSpecification;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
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

    private final ContractMasterRepository contractMasterRepository;
    private final ContractMasterGaRepository contractMasterGaRepository;
    private final ContractStatusHistoryRepository contractStatusHistoryRepository;
    private final ContractMasterEndorsementRepository contractMasterEndorsementRepository;
    private final EmployeeRepository employeeRepository;
    /** 조직 필터 공통 서비스 — 사용법은 OrgFilterService 인터페이스 Javadoc 참고 */
    private final OrgFilterService orgFilterService;
    private final CommonCodeRepository commonCodeRepository;
    private final SyClosingStoreMasterRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

    /**
     * 계약마스터 목록 조회 (다중 필터)
     * 마감 스냅샷 우선, 없으면 현재 사원 기준 폴백.
     * 모집사원코드 OR 수금사원코드로 매칭 (MSSQL IN절 2100 파라미터 제한 → 2000개씩 청크 분할)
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
            String storeCode) {

        // 마감 스냅샷 우선 (날짜 범위의 모든 월도 합집합), 없으면 현재 사원 기준 폴백
        Set<String> orgEmployeeCodes = resolveEmployeeCodesByClosingSnapshotRange(storeCode, contractDateFrom, contractDateTo);
        if (orgEmployeeCodes == null) {
            orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
        }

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
                .and(ContractMasterSpecification.productGroupEquals(productGroup));

        if (orgEmployeeCodes == null) {
            return contractMasterRepository.findAll(baseSpec);
        }

        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // MSSQL IN절 2100 파라미터 제한 → 2000개씩 청크 분할 쿼리 후 합침
        LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        int chunkSize = 2000;

        for (int i = 0; i < codeList.size(); i += chunkSize) {
            Set<String> chunk = new HashSet<>(codeList.subList(i, Math.min(i + chunkSize, codeList.size())));

            // 모집사원코드 기준
            List<ContractMaster> byRecruit = contractMasterRepository.findAll(
                    baseSpec.and(ContractMasterSpecification.recruitEmployeeCodeIn(chunk)));
            for (ContractMaster c : byRecruit) {
                merged.put(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c);
            }

            // 수금사원코드 기준
            List<ContractMaster> byCollection = contractMasterRepository.findAll(
                    baseSpec.and(ContractMasterSpecification.collectionEmployeeCodeIn(chunk)));
            for (ContractMaster c : byCollection) {
                merged.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c);
            }
        }

        return new ArrayList<>(merged.values());
    }

    /**
     * 계약마스터_GA 목록 조회 (다중 필터)
     */
    public Page<ContractMasterGa> searchContractsGa(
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
            Pageable pageable) {

        Set<String> orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);

        Specification<ContractMasterGa> spec = Specification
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
                .and(ContractMasterGaSpecification.recruitEmployeeCodeIn(orgEmployeeCodes));

        return contractMasterGaRepository.findAll(spec, pageable);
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
            Pageable pageable) {

        ResponseContractMasterPage response = new ResponseContractMasterPage();
        try {
            List<ContractMaster> allResults = searchContractsAll(
                    insuranceCompanyCode, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractorName, insuredName,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productGroup,
                    storeCode);

            List<DtoContractMaster> dtoList = allResults.stream()
                    .map(DtoContractMaster::new)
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
            Pageable pageable) {

        ResponseContractMasterGaPage response = new ResponseContractMasterGaPage();
        try {
            Page<ContractMasterGa> page = searchContractsGa(
                    partnerCompany, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractor, insured,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productCategory,
                    storeCode,
                    pageable);

            List<DtoContractMasterGa> dtoList = page.getContent().stream()
                    .map(DtoContractMasterGa::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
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
                        .filter(e -> !"Y".equals(e.getResignedYn()))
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

        // 사원명 일괄 조회
        Map<String, String> employeeNameMap = new HashMap<>();
        if (!employeeCodes.isEmpty()) {
            List<Employee> employees = employeeRepository.findByEmployeeCodeIn(employeeCodes);
            for (Employee e : employees) {
                employeeNameMap.put(e.getEmployeeCode(), e.getEmployeeName());
            }
        }

        // 보험사명 조회 (대표코드 'I0001')
        Map<String, String> insuranceNameMap = new HashMap<>();
        List<CommonCode> insuranceCodes = commonCodeRepository.findByRepresentativeCode("I0001");
        for (CommonCode cc : insuranceCodes) {
            insuranceNameMap.put(cc.getDetailCode(), cc.getDetailName());
        }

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
            String companyName = insuranceNameMap.get(iccCode);
            if (companyName == null && iccCode != null) {
                for (Map.Entry<String, String> entry : insuranceNameMap.entrySet()) {
                    if (iccCode.contains(entry.getKey()) || entry.getKey().contains(iccCode)) {
                        companyName = entry.getValue();
                        break;
                    }
                }
            }
            dto.setInsuranceCompanyName(companyName != null ? companyName : iccCode);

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
}
