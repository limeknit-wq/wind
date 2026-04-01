package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseStoreMasterPage;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class OrganizationService {

    private final StoreMasterRepository storeMasterRepository;

    /**
     * 조직 트리 조회 (전체 점포 목록)
     */
    public List<StoreMaster> getOrgTree() {
        return storeMasterRepository.findByUseYn("Y");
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

        Specification<StoreMaster> spec = (root, query, cb) -> {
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

        return storeMasterRepository.findAll(spec);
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
     * 점포 목록 조회 (Response)
     */
    public ResponseStoreMasterPage findStoresResponse(String storeCode, String storeName, String storeClassification,
                                                       String companyCode, String channel, String headquartersCode,
                                                       String businessUnitCode, String branchCode, String useYn) {
        ResponseStoreMasterPage response = new ResponseStoreMasterPage();
        try {
            List<DtoStoreMaster> dtos = findStores(storeCode, storeName, storeClassification, companyCode,
                    channel, headquartersCode, businessUnitCode, branchCode, useYn)
                    .stream().map(DtoStoreMaster::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("점포 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
