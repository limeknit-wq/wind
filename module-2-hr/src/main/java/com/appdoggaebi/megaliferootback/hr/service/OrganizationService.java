package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoInsuranceBranchCode;
import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreChangeHistory;
import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreDPHistory;
import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreChangeHistory;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCode;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseInsuranceBranchCodePage;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreChangeHistoryPage;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreDPHistoryPage;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreMasterPage;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreChangeHistoryRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreDPHistoryRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreOSSRegistrationBranchCodeRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class OrganizationService implements OrgFilterService {

    private final StoreMasterRepository storeMasterRepository;
    private final EmployeeRepository employeeRepository;
    private final StoreOSSRegistrationBranchCodeRepository insuranceBranchCodeRepository;
    private final StoreChangeHistoryRepository storeChangeHistoryRepository;
    private final StoreDPHistoryRepository storeDPHistoryRepository;

    /** {@inheritDoc} */
    @Override
    public Set<String> findDescendantStoreCodes(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return Collections.emptySet();

        List<StoreMaster> allStores = storeMasterRepository.findAll();
        Map<String, List<String>> childrenMap = new HashMap<>();
        for (StoreMaster store : allStores) {
            String parentCode = store.getDirectStoreCode();
            if (parentCode != null && !parentCode.equals(store.getStoreCode())) {
                childrenMap.computeIfAbsent(parentCode, k -> new ArrayList<>()).add(store.getStoreCode());
            }
        }

        Set<String> result = new HashSet<>();
        result.add(storeCode);
        Queue<String> queue = new LinkedList<>();
        queue.add(storeCode);
        while (!queue.isEmpty()) {
            String current = queue.poll();
            List<String> children = childrenMap.getOrDefault(current, Collections.emptyList());
            for (String child : children) {
                if (result.add(child)) {
                    queue.add(child);
                }
            }
        }
        return result;
    }

    /** {@inheritDoc} */
    @Override
    public Set<String> resolveEmployeeCodesByStoreCode(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return null;

        Set<String> descendantCodes = findDescendantStoreCodes(storeCode);
        List<Employee> employees = employeeRepository.findByStoreCodeIn(descendantCodes);
        return employees.stream()
                .map(Employee::getEmployeeCode)
                .collect(Collectors.toSet());
    }

    /**
     * 조직 트리 조회 (전체 점포 목록)
     */
    public List<StoreMaster> getOrgTree() {
        return storeMasterRepository.findByUseYn("T");
    }

    /**
     * 상위 점포코드로 하위 조직 조회
     */
    public List<StoreMaster> findByParentStoreCode(String directStoreCode) {
        return storeMasterRepository.findByDirectStoreCode(directStoreCode);
    }

    /**
     * 점포코드로 점포 상세 조회
     */
    public Optional<StoreMaster> findByStoreCode(String storeCode) {
        return storeMasterRepository.findById(storeCode);
    }

    /**
     * 점포 목록 조회 (필터 조건 적용)
     */
    public List<StoreMaster> findStores(String storeCode, String storeName, String storeClassification,
                                        String companyCode, String channel, String headquartersCode,
                                        String businessUnitCode, String branchCode, String useYn) {

        return storeMasterRepository.findAll(buildStoreSpec(storeCode, storeName, storeClassification,
                companyCode, channel, headquartersCode, businessUnitCode, branchCode, useYn));
    }

    private Specification<StoreMaster> buildStoreSpec(String storeCode, String storeName, String storeClassification,
                                                       String companyCode, String channel, String headquartersCode,
                                                       String businessUnitCode, String branchCode, String useYn) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }
            if (storeName != null && !storeName.isEmpty()) {
                predicates.add(cb.like(root.get("storeName"), "%" + storeName + "%"));
            }
            if (storeClassification != null && !storeClassification.isEmpty()) {
                predicates.add(cb.equal(root.get("storeClassification"), storeClassification));
            }
            if (companyCode != null && !companyCode.isEmpty()) {
                predicates.add(cb.equal(root.get("companyCode"), companyCode));
            }
            if (channel != null && !channel.isEmpty()) {
                predicates.add(cb.equal(root.get("channel"), channel));
            }
            if (headquartersCode != null && !headquartersCode.isEmpty()) {
                predicates.add(cb.equal(root.get("headquartersCode"), headquartersCode));
            }
            if (businessUnitCode != null && !businessUnitCode.isEmpty()) {
                predicates.add(cb.equal(root.get("businessUnitCode"), businessUnitCode));
            }
            if (branchCode != null && !branchCode.isEmpty()) {
                predicates.add(cb.equal(root.get("branchCode"), branchCode));
            }
            if (useYn != null && !useYn.isEmpty()) {
                predicates.add(cb.equal(root.get("useYn"), useYn));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    /**
     * 점포분류로 점포 목록 조회
     */
    public List<StoreMaster> findByStoreClassification(String storeClassification) {
        return storeMasterRepository.findByStoreClassification(storeClassification);
    }

    /**
     * 전체 점포 목록 조회
     */
    public List<StoreMaster> findAll() {
        return storeMasterRepository.findAll();
    }

    /**
     * 조직 트리 조회 (Response)
     */
    public ResponseStoreMasterPage getOrgTreeResponse() {
        ResponseStoreMasterPage response = new ResponseStoreMasterPage();
        try {
            List<DtoStoreMaster> dtos = getOrgTree()
                    .stream().map(DtoStoreMaster::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("조직 트리 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 상위 점포코드로 하위 조직 조회 (Response)
     */
    public ResponseStoreMasterPage findByParentStoreCodeResponse(String directStoreCode) {
        ResponseStoreMasterPage response = new ResponseStoreMasterPage();
        try {
            List<DtoStoreMaster> dtos = findByParentStoreCode(directStoreCode)
                    .stream().map(DtoStoreMaster::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("하위 조직 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 점포코드로 점포 상세 조회 (Response)
     */
    public ResponseStoreMaster findByStoreCodeResponse(String storeCode) {
        ResponseStoreMaster response = new ResponseStoreMaster();
        try {
            StoreMaster entity = findByStoreCode(storeCode).orElse(null);
            if (entity != null) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new DtoStoreMaster(entity));
            } else {
                response.setResult(false);
                response.setMessage("점포를 찾을 수 없습니다.");
            }
        } catch (Exception e) {
            log.error("점포 상세 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 보험사지점코드 조회 (Response + 페이지네이션)
     */
    public ResponseInsuranceBranchCodePage findInsuranceBranchCodesResponse(
            String storeCode, String insuranceCompanyCode, Pageable pageable) {
        ResponseInsuranceBranchCodePage response = new ResponseInsuranceBranchCodePage();
        try {
            Specification<StoreOSSRegistrationBranchCode> spec = buildInsuranceBranchCodeSpec(storeCode, insuranceCompanyCode);
            Page<StoreOSSRegistrationBranchCode> page = insuranceBranchCodeRepository.findAll(spec, pageable);

            // StoreMaster 조직 정보를 일괄 조회
            Set<String> storeCodes = page.getContent().stream()
                    .map(StoreOSSRegistrationBranchCode::getStoreCode)
                    .collect(Collectors.toSet());
            Map<String, DtoStoreMaster> storeMap = storeMasterRepository.findAllById(storeCodes).stream()
                    .map(DtoStoreMaster::new)
                    .collect(Collectors.toMap(DtoStoreMaster::getStoreCode, Function.identity(), (a, b) -> a));

            List<DtoInsuranceBranchCode> dtos = page.getContent().stream().map(entity -> {
                DtoInsuranceBranchCode dto = new DtoInsuranceBranchCode(entity);
                dto.applyStoreMaster(storeMap.get(entity.getStoreCode()));
                return dto;
            }).toList();

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("보험사지점코드 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    private Specification<StoreOSSRegistrationBranchCode> buildInsuranceBranchCodeSpec(
            String storeCode, String insuranceCompanyCode) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }
            if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
                predicates.add(cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    /**
     * 점포변경이력 조회 (Response)
     */
    public ResponseStoreChangeHistoryPage findStoreChangeHistoryResponse(String storeCode) {
        ResponseStoreChangeHistoryPage response = new ResponseStoreChangeHistoryPage();
        try {
            List<DtoStoreChangeHistory> dtos = storeChangeHistoryRepository
                    .findByStoreCodeOrderByColUnnamedAsc(storeCode)
                    .stream().map(DtoStoreChangeHistory::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
        } catch (Exception e) {
            log.error("점포변경이력 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 조직대표이력 조회 (Response)
     */
    public ResponseStoreDPHistoryPage findStoreDPHistoryResponse(String storeCode) {
        ResponseStoreDPHistoryPage response = new ResponseStoreDPHistoryPage();
        try {
            List<DtoStoreDPHistory> dtos = storeDPHistoryRepository
                    .findByStoreCodeOrderBySerialNumberAsc(storeCode)
                    .stream().map(DtoStoreDPHistory::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
        } catch (Exception e) {
            log.error("조직대표이력 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 점포 목록 조회 (Response + 페이지네이션)
     */
    public ResponseStoreMasterPage findStoresResponse(String storeCode, String storeName, String storeClassification,
                                                       String companyCode, String channel, String headquartersCode,
                                                       String businessUnitCode, String branchCode, String useYn,
                                                       Pageable pageable) {
        ResponseStoreMasterPage response = new ResponseStoreMasterPage();
        try {
            Specification<StoreMaster> spec = buildStoreSpec(storeCode, storeName, storeClassification,
                    companyCode, channel, headquartersCode, businessUnitCode, branchCode, useYn);
            Page<StoreMaster> page = storeMasterRepository.findAll(spec, pageable);
            List<DtoStoreMaster> dtos = page.getContent().stream().map(DtoStoreMaster::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("점포 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
