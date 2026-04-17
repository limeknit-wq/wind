package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployee;
import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployee;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeePage;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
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

    /**
     * 사원 목록 조회 (필터 조건 적용)
     */
    public List<Employee> findAll(String storeCode, String employeeName, String employeeCode,
                                  String employmentType, String joinType, String headquartersCode,
                                  String businessUnitCode, String branchCode, String channel) {

        return employeeRepository.findAll(buildEmployeeSpec(storeCode, employeeName, employeeCode,
                employmentType, joinType, headquartersCode, businessUnitCode, branchCode, channel));
    }

    private Specification<Employee> buildEmployeeSpec(String storeCode, String employeeName, String employeeCode,
                                                       String employmentType, String joinType, String headquartersCode,
                                                       String businessUnitCode, String branchCode, String channel) {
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
                                                 Pageable pageable) {
        ResponseEmployeePage response = new ResponseEmployeePage();
        try {
            Specification<Employee> spec = buildEmployeeSpec(storeCode, employeeName, employeeCode,
                    employmentType, joinType, headquartersCode, businessUnitCode, branchCode, channel);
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
                                                            Pageable pageable) {
        ResponseEmployeePage response = new ResponseEmployeePage();
        try {
            // 조직 필터: BFS로 하위 점포 조회
            Set<String> descendantCodes = null;
            if (storeCode != null && !storeCode.isEmpty()) {
                descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            }

            final Set<String> orgCodes = descendantCodes;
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
                // 입사일자 범위 필터
                if (dateFrom != null && !dateFrom.isEmpty()) {
                    predicates.add(cb.greaterThanOrEqualTo(root.get("joinDate"), dateFrom));
                }
                if (dateTo != null && !dateTo.isEmpty()) {
                    predicates.add(cb.lessThanOrEqualTo(root.get("joinDate"), dateTo));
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
     * Employee 목록에 storeName을 배치 조인으로 채움
     */
    private List<DtoEmployee> enrichWithStoreNames(List<Employee> employees) {
        Set<String> storeCodes = employees.stream()
                .map(Employee::getStoreCode)
                .filter(c -> c != null && !c.isBlank())
                .collect(Collectors.toSet());

        Map<String, String> storeNameMap = storeCodes.isEmpty() ? Map.of() :
                storeMasterRepository.findAllById(storeCodes).stream()
                        .collect(Collectors.toMap(StoreMaster::getStoreCode, StoreMaster::getStoreName, (a, b) -> a));

        return employees.stream().map(emp -> {
            DtoEmployee dto = new DtoEmployee(emp);
            if (emp.getStoreCode() != null) {
                dto.setStoreName(storeNameMap.getOrDefault(emp.getStoreCode(), ""));
            }
            return dto;
        }).toList();
    }
}
