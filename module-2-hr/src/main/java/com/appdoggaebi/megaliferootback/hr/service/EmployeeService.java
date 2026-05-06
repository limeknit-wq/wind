package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployee;
import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployee;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeePage;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import jakarta.persistence.EntityManager;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EmployeeService {

    private final EmployeeRepository employeeRepository;
    private final StoreMasterRepository storeMasterRepository;
    private final OrganizationService organizationService;
    private final EntityManager entityManager;

    /**
     * 사원 목록 조회 (필터 조건 적용)
     */
    public List<Employee> findAll(String storeCode, String employeeName, String employeeCode,
                                  String employmentType, String joinType, String headquartersCode,
                                  String businessUnitCode, String branchCode, String channel) {

        return employeeRepository.findAll(buildEmployeeSpec(storeCode, employeeName, employeeCode,
                employmentType, joinType, headquartersCode, businessUnitCode, branchCode, channel,
                null, null, null));
    }

    private Specification<Employee> buildEmployeeSpec(String storeCode, String employeeName, String employeeCode,
                                                       String employmentType, String joinType, String headquartersCode,
                                                       String businessUnitCode, String branchCode, String channel,
                                                       String rankCode, String positionCode, String uniqueNumber) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }
            if (employeeName != null && !employeeName.isEmpty()) {
                predicates.add(cb.like(root.get("employeeName"), "%" + employeeName + "%"));
            }
            if (employeeCode != null && !employeeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("employeeCode"), employeeCode));
            }
            if (employmentType != null && !employmentType.isEmpty()) {
                predicates.add(cb.equal(root.get("employmentType"), employmentType));
            }
            if (joinType != null && !joinType.isEmpty()) {
                predicates.add(cb.equal(root.get("joinType"), joinType));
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
            if (channel != null && !channel.isEmpty()) {
                predicates.add(cb.equal(root.get("channel"), channel));
            }
            if (rankCode != null && !rankCode.isEmpty()) {
                predicates.add(cb.equal(root.get("rankCode"), rankCode));
            }
            if (positionCode != null && !positionCode.isEmpty()) {
                predicates.add(cb.equal(root.get("positionCode"), positionCode));
            }
            if (uniqueNumber != null && !uniqueNumber.isEmpty()) {
                predicates.add(cb.like(root.get("uniqueNumber"), "%" + uniqueNumber + "%"));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    /**
     * 사원코드로 사원 상세 조회
     */
    public Optional<Employee> findByEmployeeCode(String employeeCode) {
        return employeeRepository.findById(employeeCode);
    }

    /**
     * 사원명으로 검색
     */
    public List<Employee> searchByName(String employeeName) {
        return employeeRepository.findByEmployeeNameContaining(employeeName);
    }

    /**
     * 사원현황 조회 (조직별 + 재직구분)
     */
    public List<Employee> findEmployeeStatus(String storeCode, String headquartersCode,
                                              String businessUnitCode, String branchCode,
                                              String employmentType, String resignedYn) {

        return employeeRepository.findAll(buildEmployeeStatusSpec(storeCode, headquartersCode,
                businessUnitCode, branchCode, employmentType, resignedYn));
    }

    private Specification<Employee> buildEmployeeStatusSpec(String storeCode, String headquartersCode,
                                                             String businessUnitCode, String branchCode,
                                                             String employmentType, String resignedYn) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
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
            if (employmentType != null && !employmentType.isEmpty()) {
                predicates.add(cb.equal(root.get("employmentType"), employmentType));
            }
            if (resignedYn != null && !resignedYn.isEmpty()) {
                predicates.add(cb.equal(root.get("resignedYn"), resignedYn));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    /**
     * 전체 사원 목록 조회
     */
    public List<Employee> findAll() {
        return employeeRepository.findAll();
    }

    /**
     * 사원 목록 조회 (Response + 페이지네이션)
     */
    public ResponseEmployeePage findAllResponse(String storeCode, String employeeName, String employeeCode,
                                                 String employmentType, String joinType, String headquartersCode,
                                                 String businessUnitCode, String branchCode, String channel,
                                                 String rankCode, String positionCode, String uniqueNumber,
                                                 String dateType, String dateFrom, String dateTo,
                                                 String closedOrgInclude, Pageable pageable) {
        ResponseEmployeePage response = new ResponseEmployeePage();
        try {
            // 필터 조건이 있으면 BFS, 없으면 directStore 직속 매칭 (빠름)
            boolean hasFilters = (employeeName != null && !employeeName.isEmpty())
                    || (employeeCode != null && !employeeCode.isEmpty())
                    || (employmentType != null && !employmentType.isEmpty())
                    || (rankCode != null && !rankCode.isEmpty())
                    || (positionCode != null && !positionCode.isEmpty())
                    || (uniqueNumber != null && !uniqueNumber.isEmpty())
                    || (dateFrom != null && !dateFrom.isEmpty())
                    || (dateTo != null && !dateTo.isEmpty());

            Specification<Employee> spec;
            if (storeCode != null && !storeCode.isEmpty() && !hasFilters) {
                // 트리 클릭: directStore 직속 조회 (BFS 없이 빠름)
                spec = buildEmployeeSpec(null, null, null,
                        null, joinType, headquartersCode, businessUnitCode, branchCode, channel,
                        null, null, null);
                final String sc = storeCode;
                spec = spec.and((root, query, cb) -> cb.or(
                        cb.equal(root.get("directStore"), sc),
                        cb.equal(root.get("storeCode"), sc)
                ));
            } else if (storeCode != null && !storeCode.isEmpty()) {
                // 검색 버튼: BFS 하위 조직 포함
                Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
                final Set<String> orgCodes = descendantCodes;
                spec = buildEmployeeSpec(null, employeeName, employeeCode,
                        employmentType, joinType, headquartersCode, businessUnitCode, branchCode, channel,
                        rankCode, positionCode, uniqueNumber);
                if (!orgCodes.isEmpty()) {
                    spec = spec.and((root, query, cb) -> cb.or(
                            root.get("storeCode").in(orgCodes),
                            root.get("directStore").in(orgCodes)
                    ));
                }
            } else {
                spec = buildEmployeeSpec(null, employeeName, employeeCode,
                        employmentType, joinType, headquartersCode, businessUnitCode, branchCode, channel,
                        rankCode, positionCode, uniqueNumber);
            }
            // Add date range filter
            if (dateFrom != null && !dateFrom.isEmpty()) {
                String field = "resignation".equals(dateType) ? "resignDate" : "joinDate";
                final String df = dateFrom;
                spec = spec.and((root, query, cb) -> cb.greaterThanOrEqualTo(root.get(field), df));
            }
            if (dateTo != null && !dateTo.isEmpty()) {
                String field = "resignation".equals(dateType) ? "resignDate" : "joinDate";
                final String dt = dateTo;
                spec = spec.and((root, query, cb) -> cb.lessThanOrEqualTo(root.get(field), dt));
            }
            Page<Employee> page = employeeRepository.findAll(spec, pageable);
            List<DtoEmployee> dtos = enrichWithStoreNames(page.getContent());
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("사원 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 사원 상세 조회 (Response)
     */
    public ResponseEmployee findByEmployeeCodeResponse(String employeeCode) {
        ResponseEmployee response = new ResponseEmployee();
        try {
            Employee entity = findByEmployeeCode(employeeCode).orElse(null);
            if (entity != null) {
                DtoEmployee dto = new DtoEmployee(entity);
                if (entity.getStoreCode() != null) {
                    storeMasterRepository.findById(entity.getStoreCode())
                            .ifPresent(s -> dto.setStoreName(s.getStoreName()));
                }
                // 주민번호$$ 복호화 (MSSQL 대칭키)
                try {
                    String decrypted = decryptResidentNumber(employeeCode);
                    if (decrypted != null) {
                        dto.setResidentNumber(decrypted);
                    }
                } catch (Exception ex) {
                    log.debug("주민번호 복호화 실패: {}", ex.getMessage());
                }
                // 사원_상세2 + 사원_계좌정보 JOIN 조회
                enrichFromSubTables(dto, employeeCode);
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(dto);
            } else {
                response.setResult(false);
                response.setMessage("사원을 찾을 수 없습니다.");
            }
        } catch (Exception e) {
            log.error("사원 상세 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 사원현황 조회 (Response + 페이지네이션)
     */
    public ResponseEmployeePage findEmployeeStatusResponse(String storeCode, String headquartersCode,
                                                            String businessUnitCode, String branchCode,
                                                            String employmentType, String resignedYn,
                                                            String dateFrom, String dateTo,
                                                            String dateType, Pageable pageable) {
        ResponseEmployeePage response = new ResponseEmployeePage();
        try {
            // 조직 필터: BFS로 하위 점포 조회
            Set<String> descendantCodes = null;
            if (storeCode != null && !storeCode.isEmpty()) {
                descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            }

            final Set<String> orgCodes = descendantCodes;
            // dateType에 따라 날짜 필드 선택 (기본: joinDate)
            final String dateField = "resignation".equals(dateType) ? "resignDate" : "joinDate";
            Specification<Employee> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();

                // 조직 필터 (BFS 하위 점포)
                if (orgCodes != null && !orgCodes.isEmpty()) {
                    predicates.add(root.get("directStore").in(orgCodes));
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
                if (employmentType != null && !employmentType.isEmpty()) {
                    predicates.add(cb.equal(root.get("employmentType"), employmentType));
                }
                if (resignedYn != null && !resignedYn.isEmpty()) {
                    predicates.add(cb.equal(root.get("resignedYn"), resignedYn));
                }
                // dateType에 따라 날짜 필드 선택 (기본: joinDate)
                if (dateFrom != null && !dateFrom.isEmpty()) {
                    predicates.add(cb.greaterThanOrEqualTo(root.get(dateField), dateFrom));
                }
                if (dateTo != null && !dateTo.isEmpty()) {
                    predicates.add(cb.lessThanOrEqualTo(root.get(dateField), dateTo));
                }

                return cb.and(predicates.toArray(new Predicate[0]));
            };

            Page<Employee> page = employeeRepository.findAll(spec, pageable);
            List<DtoEmployee> dtos = enrichWithStoreNames(page.getContent());
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("사원현황 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * Employee 목록에 storeName + rankName을 배치 조인으로 채움
     */
    private List<DtoEmployee> enrichWithStoreNames(List<Employee> employees) {
        Set<String> storeCodes = employees.stream()
                .map(Employee::getStoreCode)
                .filter(c -> c != null && !c.isBlank())
                .collect(Collectors.toSet());

        Map<String, String> storeNameMap = storeCodes.isEmpty() ? Map.of() :
                storeMasterRepository.findAllById(storeCodes).stream()
                        .collect(Collectors.toMap(StoreMaster::getStoreCode, StoreMaster::getStoreName, (a, b) -> a));

        // 직급명 배치 조회 (SY_HRCODE CL_CODE='IS10')
        Map<String, String> rankNameMap = loadRankNameMap();

        return employees.stream().map(emp -> {
            DtoEmployee dto = new DtoEmployee(emp);
            if (emp.getStoreCode() != null) {
                dto.setStoreName(storeNameMap.getOrDefault(emp.getStoreCode(), ""));
            }
            if (emp.getPositionCode() != null) {
                dto.setRankName(rankNameMap.getOrDefault(emp.getPositionCode(), ""));
            }
            return dto;
        }).toList();
    }

    /**
     * SY_HRCODE에서 직급코드 → 직급명 맵 로드 (IS10)
     */
    private Map<String, String> loadRankNameMap() {
        try {
            @SuppressWarnings("unchecked")
            List<Object[]> rows = entityManager.createNativeQuery(
                "SELECT CD_CODE, NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS10' AND CD_CODE <> '*'"
            ).getResultList();
            return rows.stream().collect(Collectors.toMap(
                r -> r[0].toString().trim(),
                r -> r[1].toString().trim(),
                (a, b) -> a
            ));
        } catch (Exception e) {
            log.debug("직급명 로드 실패: {}", e.getMessage());
            return Map.of();
        }
    }

    /**
     * 사원_상세2 + 사원_계좌정보에서 추가 필드 조회하여 DTO에 채움
     */
    private void enrichFromSubTables(DtoEmployee dto, String employeeCode) {
        try {
            // 사원_상세2: 협회등록일/말소일, 자격구분, 경력, 보험사, 교육이수 등
            @SuppressWarnings("unchecked")
            List<Object[]> detail2 = entityManager.createNativeQuery(
                "SELECT 생보협회등록일자, 생보협회말소일자, 생보자격구분, 생보협회보험사, 생보협회경력여부, " +
                "손보협회등록일자, 손보협회말소일자, 손보자격구분, 손보협회보험사, 손보협회경력여부, " +
                "생보교육이수여부, 생보교육시작일자, 생보교육종료일자, " +
                "손보교육이수여부, 손보교육시작일자, 손보교육종료일자 " +
                "FROM 사원_상세2 WHERE 사원코드 = :code"
            ).setParameter("code", employeeCode).getResultList();
            if (!detail2.isEmpty()) {
                Object[] r = detail2.get(0);
                dto.setLifeAssociationRegistrationDate(str(r[0]));
                dto.setLifeAssociationCancellationDate(str(r[1]));
                dto.setLifeQualificationCategory(str(r[2]));
                dto.setLifeAssociationInsurer(str(r[3]));
                dto.setLifeAssociationCareerYn(str(r[4]));
                dto.setNonLifeAssociationRegistrationDate(str(r[5]));
                dto.setNonLifeAssociationCancellationDate(str(r[6]));
                dto.setNonLifeQualificationCategory(str(r[7]));
                dto.setNonLifeAssociationInsurer(str(r[8]));
                dto.setNonLifeAssociationCareerYn(str(r[9]));
                dto.setLifeTrainingCompletedYn(str(r[10]));
                dto.setLifeTrainingStartDate(str(r[11]));
                dto.setLifeTrainingEndDate(str(r[12]));
                dto.setNonLifeTrainingCompletedYn(str(r[13]));
                dto.setNonLifeTrainingStartDate(str(r[14]));
                dto.setNonLifeTrainingEndDate(str(r[15]));
            }

            // 사원_상세1: 소득구분 체크박스, 생보/손보 유자격여부
            @SuppressWarnings("unchecked")
            List<Object[]> detail1 = entityManager.createNativeQuery(
                "SELECT 소득구분_근로소득, 소득구분_사업소득, 소득구분_기타소득, 소득구분_입력항목, " +
                "생보유자격여부, 손보유자격여부 " +
                "FROM 사원_상세1 WHERE 사원코드 = :code"
            ).setParameter("code", employeeCode).getResultList();
            if (!detail1.isEmpty()) {
                Object[] r = detail1.get(0);
                dto.setIncomeTypeEmployment(str(r[0]));
                dto.setIncomeTypeBusiness(str(r[1]));
                dto.setIncomeTypeOther(str(r[2]));
                dto.setIncomeTypeInput(str(r[3]));
                dto.setLifeAssociationCareerYn(dto.getLifeAssociationCareerYn() != null ? dto.getLifeAssociationCareerYn() : str(r[4]));
                dto.setNonLifeAssociationCareerYn(dto.getNonLifeAssociationCareerYn() != null ? dto.getNonLifeAssociationCareerYn() : str(r[5]));
            }

            // 사원_계좌정보: 계좌번호, 은행코드, 예금주 (최신 1건)
            @SuppressWarnings("unchecked")
            List<Object[]> acct = entityManager.createNativeQuery(
                "SELECT TOP 1 계좌번호, 은행코드, 예금주 FROM 사원_계좌정보 " +
                "WHERE 사원코드 = :code AND 종료일자 >= CONVERT(VARCHAR(8), GETDATE(), 112) " +
                "ORDER BY 시작일자 DESC"
            ).setParameter("code", employeeCode).getResultList();
            if (!acct.isEmpty()) {
                Object[] r = acct.get(0);
                dto.setAccountNumber(str(r[0]));
                dto.setBank(str(r[1]));
                dto.setAccountHolder(str(r[2]));
            }
            // SY_HRCODE: 직급명 (CL_CODE='IS10', CD_CODE=직책코드)
            if (dto.getPositionCode() != null && !dto.getPositionCode().isEmpty()) {
                @SuppressWarnings("unchecked")
                List<Object> rankName = entityManager.createNativeQuery(
                    "SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS10' AND CD_CODE = :code"
                ).setParameter("code", dto.getPositionCode()).getResultList();
                if (!rankName.isEmpty() && rankName.get(0) != null) {
                    dto.setRankName(rankName.get(0).toString().trim());
                }
            }
        } catch (Exception e) {
            log.debug("사원 부가정보 조회 실패: {}", e.getMessage());
        }
    }

    private String str(Object o) {
        return o != null ? o.toString().trim() : null;
    }

    /**
     * 주민번호$$ 복호화 — 별도 JDBC 커넥션으로 실행 (트랜잭션 오염 방지)
     */
    private String decryptResidentNumber(String employeeCode) {
        try {
            var ds = entityManager.getEntityManagerFactory()
                    .unwrap(org.hibernate.engine.spi.SessionFactoryImplementor.class)
                    .getJdbcServices().getBootstrapJdbcConnectionAccess();
            try (var conn = ds.obtainConnection()) {
                // 1) 대칭키 목록 조회
                String keyName = null;
                String certName = null;
                try (var stmt = conn.createStatement();
                     var rs = stmt.executeQuery(
                         "SELECT k.name AS key_name, c.name AS cert_name " +
                         "FROM sys.symmetric_keys k " +
                         "JOIN sys.key_encryptions ke ON k.symmetric_key_id = ke.key_id " +
                         "JOIN sys.certificates c ON ke.thumbprint = c.thumbprint " +
                         "WHERE k.name <> '##MS_DatabaseMasterKey##'")) {
                    if (rs.next()) {
                        keyName = rs.getString("key_name");
                        certName = rs.getString("cert_name");
                    }
                }
                if (keyName == null) {
                    log.debug("대칭키를 찾을 수 없음");
                    return null;
                }
                log.debug("대칭키 발견: key={}, cert={}", keyName, certName);

                // 2) OPEN → SELECT → CLOSE
                try (var stmt = conn.createStatement()) {
                    stmt.execute("OPEN SYMMETRIC KEY [" + keyName + "] DECRYPTION BY CERTIFICATE [" + certName + "]");
                }
                String decrypted = null;
                try (var ps = conn.prepareStatement(
                        "SELECT CONVERT(NVARCHAR(20), DecryptByKey([주민번호$$])) FROM [사원마스터$$] WHERE 사원코드 = ?")) {
                    ps.setString(1, employeeCode);
                    try (var rs = ps.executeQuery()) {
                        if (rs.next()) {
                            decrypted = rs.getString(1);
                        }
                    }
                }
                try (var stmt = conn.createStatement()) {
                    stmt.execute("CLOSE SYMMETRIC KEY [" + keyName + "]");
                }
                return decrypted != null ? decrypted.trim() : null;
            }
        } catch (Exception e) {
            log.debug("주민번호 복호화 실패: {}", e.getMessage());
            return null;
        }
    }
}
