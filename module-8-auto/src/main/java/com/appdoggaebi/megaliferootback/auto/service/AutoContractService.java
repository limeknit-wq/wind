package com.appdoggaebi.megaliferootback.auto.service;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractView;
import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMasterPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractViewPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsementPage;
import com.appdoggaebi.megaliferootback.auto.repository.AutoContractMasterRepository;
import com.appdoggaebi.megaliferootback.auto.repository.AutoEndorsementRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AutoContractService {

    private final AutoContractMasterRepository autoContractMasterRepository;
    private final AutoEndorsementRepository autoEndorsementRepository;
    private final StoreMasterRepository storeMasterRepository;

    @PersistenceContext
    private EntityManager entityManager;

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

        Specification<AutoContractMaster> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (organizationCode != null && !organizationCode.isEmpty()) {
                predicates.add(cb.equal(root.get("collectionEmployeeCode"), organizationCode));
            }
            if (contractDateFrom != null && !contractDateFrom.isEmpty()
                    && contractDateTo != null && !contractDateTo.isEmpty()) {
                predicates.add(cb.between(root.get("contractDate"), contractDateFrom, contractDateTo));
            }
            if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
                predicates.add(cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
            }
            if (contractStatus != null && !contractStatus.isEmpty()) {
                predicates.add(cb.equal(root.get("contractStatus"), contractStatus));
            }
            if (contractorName != null && !contractorName.isEmpty()) {
                predicates.add(cb.like(root.get("contractorName"), "%" + contractorName + "%"));
            }
            if (insuredName != null && !insuredName.isEmpty()) {
                predicates.add(cb.like(root.get("insuredName"), "%" + insuredName + "%"));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return autoContractMasterRepository.findAll(spec);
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
        return autoContractMasterRepository.findByInsuranceEndDateBetween(endDateFrom, endDateTo);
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
            Specification<AutoEndorsement> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                if (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank()) {
                    predicates.add(cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
                }
                if (endorsementType != null && !endorsementType.isBlank()) {
                    predicates.add(cb.equal(root.get("endorsementType"), endorsementType));
                }
                if (dateFrom != null && !dateFrom.isBlank()) {
                    predicates.add(cb.greaterThanOrEqualTo(root.get("DateValue"), dateFrom));
                }
                if (dateTo != null && !dateTo.isBlank()) {
                    predicates.add(cb.lessThanOrEqualTo(root.get("DateValue"), dateTo));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            List<AutoEndorsement> list = autoEndorsementRepository.findAll(spec);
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
    // JOIN 기반 조회 (사원마스터$$ + 점포마스터)
    // ══════════════════════════════════════════════════════════

    private static final String VIEW_SELECT =
            "SELECT a.[계약번호], a.[계약일자], a.[차량번호], a.[보험사코드], a.[증권번호], " +
            "a.[보험종목], a.[보험시작일자], a.[보험종료일자], a.[피보험자번호], a.[피보험자명], " +
            "a.[수금사원코드], a.[설계사원코드], a.[계약상태], a.[이전계약사], " +
            "a.[보험료], a.[초회보험료], a.[최종보험료], a.[납입방법], a.[납입회차], " +
            "a.[물건구분], a.[인수구분], a.[보종], a.[상품명], a.[차량구분], " +
            "a.[차량명], a.[연식], a.[CC], a.[톤탑승자수], a.[이관구분], " +
            "a.[계약자명], a.[기타사항], a.[등급], a.[차량가액], " +
            "e1.[사원명] AS 수금사원명, e1.[점포코드] AS 수금점포코드, s1.[점포명] AS 수금점포명, " +
            "e2.[사원명] AS 설계사원명, e2.[점포코드] AS 설계점포코드, s2.[점포명] AS 설계점포명 ";

    private static final String VIEW_FROM =
            "FROM [자동차_계약마스터] a " +
            "LEFT JOIN [사원마스터$$] e1 ON a.[수금사원코드] = e1.[사원코드] " +
            "LEFT JOIN [점포마스터] s1 ON e1.[점포코드] = s1.[점포코드] " +
            "LEFT JOIN [사원마스터$$] e2 ON a.[설계사원코드] = e2.[사원코드] " +
            "LEFT JOIN [점포마스터] s2 ON e2.[점포코드] = s2.[점포코드] ";

    /**
     * 자동차 계약 목록 조회 (JOIN 포함 - 사원명, 점포명)
     */
    @SuppressWarnings("unchecked")
    public ResponseAutoContractViewPage findContractViewsResponse(
            String organizationCode,
            String contractDateFrom, String contractDateTo,
            String insuranceCompanyCode, String contractStatus,
            String contractorName, String insuredName,
            String vehicleNumber, String vehicleCategory,
            String insuranceType, Long contractNumber) {

        ResponseAutoContractViewPage response = new ResponseAutoContractViewPage();
        try {
            StringBuilder sql = new StringBuilder();
            sql.append(VIEW_SELECT);
            sql.append(VIEW_FROM);
            sql.append("WHERE 1=1 ");

            List<Object> params = new ArrayList<>();
            int paramIdx = 1;

            if (contractNumber != null) {
                sql.append("AND a.[계약번호] = ?").append(paramIdx).append(" ");
                params.add(contractNumber);
                paramIdx++;
            }
            if (organizationCode != null && !organizationCode.isEmpty()) {
                // CTE 재귀로 하위 조직 전체 포함 (점포마스터 직상점포코드 체인)
                String cte = "WITH OrgTree AS (" +
                        "SELECT [점포코드] FROM [점포마스터] WHERE [점포코드] = ?" + paramIdx + " " +
                        "UNION ALL " +
                        "SELECT s.[점포코드] FROM [점포마스터] s INNER JOIN OrgTree o ON s.[직상점포코드] = o.[점포코드] " +
                        "WHERE s.[점포코드] <> s.[직상점포코드]) ";
                // CTE를 쿼리 앞에 삽입
                sql.insert(0, cte);
                sql.append("AND (e1.[점포코드] IN (SELECT [점포코드] FROM OrgTree) OR e1.[직상점포] IN (SELECT [점포코드] FROM OrgTree) OR e2.[점포코드] IN (SELECT [점포코드] FROM OrgTree) OR e2.[직상점포] IN (SELECT [점포코드] FROM OrgTree)) ");
                params.add(organizationCode);
                paramIdx++;
            }
            if (contractDateFrom != null && !contractDateFrom.isEmpty()
                    && contractDateTo != null && !contractDateTo.isEmpty()) {
                sql.append("AND a.[계약일자] BETWEEN ?").append(paramIdx).append(" AND ?").append(paramIdx + 1).append(" ");
                params.add(contractDateFrom);
                params.add(contractDateTo);
                paramIdx += 2;
            }
            if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
                sql.append("AND a.[보험사코드] = ?").append(paramIdx).append(" ");
                params.add(insuranceCompanyCode);
                paramIdx++;
            }
            if (contractStatus != null && !contractStatus.isEmpty()) {
                sql.append("AND a.[계약상태] = ?").append(paramIdx).append(" ");
                params.add(contractStatus);
                paramIdx++;
            }
            if (contractorName != null && !contractorName.isEmpty()) {
                sql.append("AND a.[계약자명] LIKE ?").append(paramIdx).append(" ");
                params.add("%" + contractorName + "%");
                paramIdx++;
            }
            if (insuredName != null && !insuredName.isEmpty()) {
                sql.append("AND a.[피보험자명] LIKE ?").append(paramIdx).append(" ");
                params.add("%" + insuredName + "%");
                paramIdx++;
            }
            if (vehicleNumber != null && !vehicleNumber.isEmpty()) {
                sql.append("AND a.[차량번호] LIKE ?").append(paramIdx).append(" ");
                params.add("%" + vehicleNumber + "%");
                paramIdx++;
            }
            if (vehicleCategory != null && !vehicleCategory.isEmpty()) {
                sql.append("AND a.[차량구분] = ?").append(paramIdx).append(" ");
                params.add(vehicleCategory);
                paramIdx++;
            }
            if (insuranceType != null && !insuranceType.isEmpty()) {
                sql.append("AND a.[보종] = ?").append(paramIdx).append(" ");
                params.add(insuranceType);
                paramIdx++;
            }

            sql.append("ORDER BY a.[계약일자] DESC, a.[계약번호] DESC");

            Query query = entityManager.createNativeQuery(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                query.setParameter(i + 1, params.get(i));
            }

            List<Object[]> resultList = query.getResultList();
            List<DtoAutoContractView> dtoList = resultList.stream()
                    .map(DtoAutoContractView::fromNativeQuery)
                    .collect(Collectors.toList());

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

    private Set<String> findDescendantStoreCodes(String parentStoreCode) {
        Set<String> result = new HashSet<>();
        Queue<String> queue = new LinkedList<>();
        queue.add(parentStoreCode);
        Map<String, List<String>> parentToChildren = new HashMap<>();
        storeMasterRepository.findAll().forEach(sm -> {
            if (sm.getDirectStoreCode() != null) {
                parentToChildren.computeIfAbsent(sm.getDirectStoreCode(), k -> new ArrayList<>())
                        .add(sm.getStoreCode());
            }
        });
        while (!queue.isEmpty()) {
            String current = queue.poll();
            List<String> children = parentToChildren.getOrDefault(current, List.of());
            for (String child : children) {
                if (!child.equals(current) && result.add(child)) {
                    queue.add(child);
                }
            }
        }
        return result;
    }
}
