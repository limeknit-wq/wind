package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.common.service.ClosingDataProvider;
import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto3_Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployee;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeePage;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterQdslRepository;
import jakarta.persistence.EntityManager;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EmployeeService {

    private final EmployeeQdslRepository employeeRepository;
    private final StoreMasterQdslRepository storeMasterRepository;
    private final OrganizationService organizationService;
    private final ClosingDataProvider closingDataProvider;
    private final EntityManager entityManager;

    /** 재직구분 코드→한글명 매핑 (FC: 위촉/해촉, 내근: 재직/퇴직) */
    private static final Map<String, String> EMPLOYMENT_TYPE_MAP = Map.of(
            "001", "위촉", "002", "해촉", "003", "후보자",
            "100", "재직", "101", "퇴직", "102", "후보자"
    );
    /** 사원구분 코드→한글명 매핑 */
    private static final Map<String, String> EMPLOYEE_TYPE_MAP = Map.of(
            "001", "영업사원", "002", "내근"
    );

    /**
     * 사원코드로 사원 상세 조회
     */
    public Optional<Employee> findByEmployeeCode(String employeeCode) {
        return employeeRepository.findById(employeeCode);
    }

    /**
     * 사원 목록 조회 (Response + 페이지네이션)
     */
    public ResponseEmployeePage findAllResponse(String storeCode, String employeeName, String employeeCode,
                                                 String employmentType, String joinType, String headquartersCode,
                                                 String businessUnitCode, String branchCode, String channel,
                                                 String rankCode, String positionCode, String uniqueNumber,
                                                 String dateType, String dateFrom, String dateTo,
                                                 String closedOrgInclude, String directOnly, Pageable pageable) {
        ResponseEmployeePage response = new ResponseEmployeePage();
        try {
            storeCode = closingDataProvider.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
            Set<String> empCodeFilter = null;
            Set<String> orgCodes = null;
            if (storeCode != null && !storeCode.isEmpty()) {
                if ("true".equalsIgnoreCase(directOnly)) {
                    // 직속 사원만 조회: directStore 또는 storeCode가 정확히 일치하는 사원
                    orgCodes = Set.of(storeCode);
                } else {
                    // BFS 기반 조직필터: SY_마감_사원마스터 스냅샷 기반 사원코드 필터
                    empCodeFilter = closingDataProvider.getOrgEmployeeCodes(storeCode, true);
                }
            }

            String dateField = "resignation".equals(dateType) ? "resignDate" : "joinDate";
            List<Employee> allResults = employeeRepository.search(
                    employeeName, employeeCode, employmentType, joinType,
                    headquartersCode, businessUnitCode, branchCode, channel,
                    rankCode, positionCode, uniqueNumber, orgCodes,
                    empCodeFilter,
                    dateField, dateFrom, dateTo);

            // 수동 페이지네이션
            int start = (int) pageable.getOffset();
            int end = Math.min(start + pageable.getPageSize(), allResults.size());
            List<Employee> pageContent = (start >= allResults.size()) ? List.of() : allResults.subList(start, end);
            PageImpl<Employee> page = new PageImpl<>(pageContent, pageable, allResults.size());

            List<Dto3_Employee> dtos = enrichWithStoreNames(page.getContent());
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
                Dto3_Employee dto = new Dto3_Employee(entity);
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

                // 조직 계층명 채우기 (소속에 상위조직 전부 표시)
                String directStore = entity.getDirectStore();
                if (directStore != null && !directStore.isBlank()) {
                    Map<String, String[]> storeMap = loadStoreHierarchyMap();
                    getOrgHierarchy(dto, directStore, storeMap);
                    // 소속 전체 경로 조합 (예: 메가라이프 > 씨제이N본부 > 지점명)
                    StringBuilder fullPath = new StringBuilder();
                    if (dto.getBusinessUnitName() != null) fullPath.append(dto.getBusinessUnitName());
                    if (dto.getHeadquartersName() != null) {
                        if (fullPath.length() > 0) fullPath.append(" > ");
                        fullPath.append(dto.getHeadquartersName());
                    }
                    if (dto.getBranchName() != null) {
                        if (fullPath.length() > 0) fullPath.append(" > ");
                        fullPath.append(dto.getBranchName());
                    }
                    if (dto.getCenterName() != null && !dto.getCenterName().equals(dto.getBranchName())) {
                        if (fullPath.length() > 0) fullPath.append(" > ");
                        fullPath.append(dto.getCenterName());
                    }
                    if (dto.getTeamName() != null) {
                        if (fullPath.length() > 0) fullPath.append(" > ");
                        fullPath.append(dto.getTeamName());
                    }
                    dto.setStoreName(fullPath.toString());
                }

                // 휴대폰 복호화
                try {
                    String mobile = decryptField(employeeCode, "핸드폰2$$");
                    if (mobile != null) dto.setMobile(mobile);
                } catch (Exception ex) {
                    log.debug("휴대폰 복호화 실패: {}", ex.getMessage());
                }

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
                                                            String employeeCode, String employeeName,
                                                            String employmentType, String resignedYn,
                                                            String dateFrom, String dateTo,
                                                            String dateType, Pageable pageable) {
        ResponseEmployeePage response = new ResponseEmployeePage();
        try {
            // 조직필터: SY_마감_사원마스터 스냅샷 기반 사원코드 필터 (MegaNet 동일)
            storeCode = closingDataProvider.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
            Set<String> empCodeFilter = null;
            if (storeCode != null && !storeCode.isEmpty()) {
                empCodeFilter = closingDataProvider.getOrgEmployeeCodes(storeCode, true);
            }

            String dateField = "resignation".equals(dateType) ? "resignDate" : "joinDate";
            List<Employee> allResults = employeeRepository.search(
                    employeeName, employeeCode, employmentType, null /*joinType*/,
                    headquartersCode, null /*businessUnitCode*/, branchCode, null /*channel*/,
                    null /*rankCode*/, null /*positionCode*/, null /*uniqueNumber*/, null /*orgCodes*/,
                    empCodeFilter,
                    dateField, dateFrom, dateTo);

            // 추가 필터: resignedYn (search에 없으므로 후처리)
            if (resignedYn != null && !resignedYn.isEmpty()) {
                allResults = allResults.stream()
                        .filter(e -> resignedYn.equals(e.getResignedYn()))
                        .toList();
            }

            // 수동 페이지네이션
            int start = (int) pageable.getOffset();
            int end = Math.min(start + pageable.getPageSize(), allResults.size());
            List<Employee> pageContent = (start >= allResults.size()) ? List.of() : allResults.subList(start, end);
            PageImpl<Employee> page = new PageImpl<>(pageContent, pageable, allResults.size());

            List<Dto3_Employee> dtos = enrichForStatusGrid(page.getContent());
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
    private List<Dto3_Employee> enrichWithStoreNames(List<Employee> employees) {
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
            Dto3_Employee dto = new Dto3_Employee(emp);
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
     * 사원현황 그리드용 종합 enrichment — 배치 네이티브 SQL + 조직 트리 탐색
     * Fiddler SawonList 기준: 조직명, 협회정보, 영업게시일, 유치사원명 등
     */
    @SuppressWarnings("unchecked")
    private List<Dto3_Employee> enrichForStatusGrid(List<Employee> employees) {
        if (employees.isEmpty()) return List.of();

        // 1. 기본 DTO 생성 + storeName + rankName (기존 로직)
        List<Dto3_Employee> dtos = enrichWithStoreNames(employees);

        // 2. 사원코드 목록 추출
        List<String> empCodes = employees.stream()
                .map(Employee::getEmployeeCode)
                .filter(c -> c != null && !c.isBlank())
                .toList();
        if (empCodes.isEmpty()) return dtos;

        // 3. 점포마스터 전체 로드 → 트리 탐색용 맵
        Map<String, String[]> storeMap = loadStoreHierarchyMap(); // code → [name, parentCode, level]

        // 4. 배치 네이티브 SQL: 생년월일, 협회정보, 영업게시일, 유치사원명 조회
        try {
            Map<String, Object[]> extraMap = new HashMap<>();
            for (int i = 0; i < empCodes.size(); i += 2000) {
                List<String> chunk = empCodes.subList(i, Math.min(i + 2000, empCodes.size()));
                String placeholders = String.join(",", chunk.stream().map(c -> "'" + c.replace("'", "''") + "'").toList());

                String sql =
                    "SELECT e.사원코드, " +
                    "  CASE WHEN e.실제생일 IS NOT NULL AND e.실제생일 <> '' THEN e.실제생일 " +
                    "       WHEN e.주민번호 IS NOT NULL AND LEN(e.주민번호) >= 6 THEN SUBSTRING(e.주민번호, 1, 6) " +
                    "       ELSE '' END as 생년월일, " +
                    "  s_assoc.협회신고명 as 협회지점명, " +
                    "  d2.생보자격구분 as 생보협회자격, " +
                    "  d2.생보협회등록일자, " +
                    "  d2.생보협회말소일자, " +
                    "  d2.손보협회등록일자, " +
                    "  d2.손보협회말소일자, " +
                    "  d1.영업게시일, " +
                    "  e_intro.사원명 as 유치사원명 " +
                    "FROM [사원마스터$$] e " +
                    "LEFT JOIN [점포마스터] s_assoc ON RIGHT('0000000000' + e.소속지점협회코드, 10) = s_assoc.점포코드 " +
                    "LEFT JOIN [사원_상세1] d1 ON e.사원코드 = d1.사원코드 " +
                    "LEFT JOIN [사원_상세2] d2 ON e.사원코드 = d2.사원코드 " +
                    "LEFT JOIN [사원마스터$$] e_intro ON e.도입자사원코드 = e_intro.사원코드 " +
                    "WHERE e.사원코드 IN (" + placeholders + ")";

                List<Object[]> rows = entityManager.createNativeQuery(sql).getResultList();
                for (Object[] r : rows) {
                    String code = str(r[0]);
                    if (code != null) extraMap.put(code, r);
                }
            }

            // 5. DTO에 매핑 + 조직 트리 탐색으로 조직명 채우기 + 코드→한글명
            for (Dto3_Employee dto : dtos) {
                // 조직명: 직상점포 → 트리 상위 탐색
                String directStore = dto.getDirectStore();
                if (directStore != null && !directStore.isBlank()) {
                    getOrgHierarchy(dto, directStore, storeMap);
                }

                // 재직구분 코드→한글명 변환
                dto.setEmploymentType(EMPLOYMENT_TYPE_MAP.getOrDefault(dto.getEmploymentType(), dto.getEmploymentType()));
                // 사원구분 코드→한글명 변환
                dto.setEmployeeType(EMPLOYEE_TYPE_MAP.getOrDefault(dto.getEmployeeType(), dto.getEmployeeType()));

                Object[] r = extraMap.get(dto.getEmployeeCode());
                if (r == null) continue;

                dto.setBirthDate(str(r[1]));
                dto.setAssociationDeclarationName(str(r[2]));
                dto.setLifeQualificationCategory(str(r[3]));
                dto.setLifeAssociationRegistrationDate(str(r[4]));
                dto.setLifeAssociationCancellationDate(str(r[5]));
                dto.setNonLifeAssociationRegistrationDate(str(r[6]));
                dto.setNonLifeAssociationCancellationDate(str(r[7]));
                dto.setBusinessStartDate(str(r[8]));
                dto.setIntroducerEmployeeName(str(r[9]));
            }
        } catch (Exception e) {
            log.warn("사원현황 그리드 enrichment 실패: {}", e.getMessage());
        }

        return dtos;
    }

    /**
     * 점포마스터 전체 로드 → code → [name, parentCode, level]
     */
    @SuppressWarnings("unchecked")
    private Map<String, String[]> loadStoreHierarchyMap() {
        Map<String, String[]> map = new HashMap<>();
        try {
            List<Object[]> rows = entityManager.createNativeQuery(
                "SELECT 점포코드, 점포명, 직상점포코드, 점포레벨 FROM [점포마스터]"
            ).getResultList();
            for (Object[] r : rows) {
                String code = str(r[0]);
                if (code != null) {
                    map.put(code, new String[]{str(r[1]), str(r[2]), str(r[3])});
                }
            }
        } catch (Exception e) {
            log.warn("점포마스터 로드 실패: {}", e.getMessage());
        }
        return map;
    }

    /**
     * 직상점포에서 트리를 타고 올라가며 조직 계층명 (사업단, 본부, 지점, 센터, 팀) 채우기
     * 점포레벨: 0=그룹(메가(주)), 1=사업단(메가라이프), 2=본부(씨제이N본부), 4=지점, 5=센터/팀
     */
    private void getOrgHierarchy(Dto3_Employee dto, String startCode, Map<String, String[]> storeMap) {
        // 직상점포(센터) 이름
        String[] startStore = storeMap.get(startCode);
        if (startStore == null) return;
        dto.setCenterName(startStore[0]);

        // 트리를 타고 올라가며 레벨별 이름 수집
        String current = startCode;
        int depth = 0;
        while (current != null && depth < 10) {
            String[] store = storeMap.get(current);
            if (store == null) break;
            String name = store[0];
            String parentCode = store[1];
            String level = store[2];

            if ("1".equals(level)) {
                dto.setBusinessUnitName(name);
            } else if ("2".equals(level)) {
                dto.setHeadquartersName(name);
            } else if ("3".equals(level)) {
                // level 3이 존재하면 지점으로 매핑 (일부 조직에서 사용)
                if (dto.getBranchName() == null) {
                    dto.setBranchName(name);
                }
            } else if ("4".equals(level)) {
                dto.setBranchName(name);
            } else if ("5".equals(level) && !current.equals(startCode)) {
                dto.setTeamName(name);
            }

            current = parentCode;
            depth++;
        }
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
    private void enrichFromSubTables(Dto3_Employee dto, String employeeCode) {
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
                "SELECT TOP 1 a.계좌번호, a.은행코드, a.예금주, h.NM_CODE " +
                "FROM 사원_계좌정보 a " +
                "LEFT JOIN SY_HRCODE h ON h.CL_CODE = 'SY24' AND h.CD_CODE = a.은행코드 " +
                "WHERE a.사원코드 = :code AND a.종료일자 >= CONVERT(VARCHAR(8), GETDATE(), 112) " +
                "ORDER BY a.시작일자 DESC"
            ).setParameter("code", employeeCode).getResultList();
            if (!acct.isEmpty()) {
                Object[] r = acct.get(0);
                dto.setAccountNumber(str(r[0]));
                // 은행명 우선, 없으면 코드 표시
                String bankName = str(r[3]);
                dto.setBank(bankName != null && !bankName.isEmpty() ? bankName : str(r[1]));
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
     * 특정 암호화 컬럼 복호화 (핸드폰2$$ 등)
     */
    private String decryptField(String employeeCode, String columnName) {
        try {
            var ds = entityManager.getEntityManagerFactory()
                    .unwrap(org.hibernate.engine.spi.SessionFactoryImplementor.class)
                    .getJdbcServices().getBootstrapJdbcConnectionAccess();
            try (var conn = ds.obtainConnection()) {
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
                if (keyName == null) return null;
                try (var stmt = conn.createStatement()) {
                    stmt.execute("OPEN SYMMETRIC KEY [" + keyName + "] DECRYPTION BY CERTIFICATE [" + certName + "]");
                }
                String decrypted = null;
                try (var ps = conn.prepareStatement(
                        "SELECT CONVERT(NVARCHAR(100), DecryptByKey([" + columnName + "])) FROM [사원마스터$$] WHERE 사원코드 = ?")) {
                    ps.setString(1, employeeCode);
                    try (var rs = ps.executeQuery()) {
                        if (rs.next()) decrypted = rs.getString(1);
                    }
                }
                try (var stmt = conn.createStatement()) {
                    stmt.execute("CLOSE SYMMETRIC KEY [" + keyName + "]");
                }
                return decrypted != null ? decrypted.trim() : null;
            }
        } catch (Exception e) {
            log.debug("필드 복호화 실패 ({}): {}", columnName, e.getMessage());
            return null;
        }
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
