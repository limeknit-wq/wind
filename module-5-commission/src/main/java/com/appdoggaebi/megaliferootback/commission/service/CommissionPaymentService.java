package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_PayPaymentByItem;
import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_PayPaymentByPolicy;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionONameByItem;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionPolicyNumber2ByItem;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionDetailEmployeePage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByItemPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByPolicyPage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionDetailEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionShareHolderQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayPaymentCommissionONameByItemQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayPaymentCommissionPolicyNumber2ByItemQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;

import jakarta.annotation.PostConstruct;
import org.springframework.jdbc.core.JdbcTemplate;
import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionPaymentService {

    private final PayPaymentCommissionONameByItemQdslRepository payByNameRepository;
    private final PayPaymentCommissionPolicyNumber2ByItemQdslRepository payByPolicyRepository;
    private final CommissionDetailEmployeeQdslRepository commissionDetailEmployeeRepository;
    private final CommissionShareHolderQdslRepository commissionShareHolderRepository;
    private final ClosingDataCacheService closingDataCacheService;
    private final JdbcTemplate jdbcTemplate;

    @PostConstruct
    void ensureIndexes() {
        String[][] indexes = {
            {"idx_수수료상세_사원_업적년월_본부", "수수료상세_사원", "업적년월, 본부코드"},
            {"idx_수수료상세_사원_업적년월_제휴사", "수수료상세_사원", "업적년월, 제휴사"},
            // 미환수마스터 — 사원별 최신행 서브쿼리 속도개선
            {"idx_미환수마스터_사원코드_미환수일자", "미환수마스터", "사원코드, 미환수일자"},
            // 수수료적립 — 사원별 최신행 서브쿼리 속도개선
            {"idx_수수료적립_사원코드_적립일자", "수수료적립", "사원코드, 적립일자"},
            // 수수료집계_사원_메가넷 — 업적일자 + 사원코드 조회 속도개선
            {"idx_수수료집계_사원_메가넷_업적일자", "수수료집계_사원_메가넷", "업적일자"},
        };
        for (String[] idx : indexes) {
            try {
                jdbcTemplate.execute(
                    "IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name='" + idx[0] + "') " +
                    "CREATE NONCLUSTERED INDEX " + idx[0] + " ON dbo." + idx[1] + " (" + idx[2] + ")");
                log.info("인덱스 확인/생성 완료: {}", idx[0]);
            } catch (Exception e) {
                log.warn("인덱스 생성 실패 {}: {}", idx[0], e.getMessage());
            }
        }
    }

    // ──────────────────────────────────────────────────
    // 지급수수료(설계사별) - Pay_지급수수료_인명별항목
    // ──────────────────────────────────────────────────

    /**
     * 설계사별 지급수수료 - 필터 조건에 따른 동적 조회
     */
    public List<PayPaymentCommissionONameByItem> searchPaymentByAgent(
            String paymentMonth,
            String employeeCode,
            String commissionCode) {

        return payByNameRepository.search(paymentMonth, employeeCode, commissionCode);
    }

    // ──────────────────────────────────────────────────
    // 지급수수료(증번별) - Pay_지급수수료_증권번호별항목
    // ──────────────────────────────────────────────────

    /**
     * 증권번호별 지급수수료 - 필터 조건에 따른 동적 조회
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> searchPaymentByPolicy(
            String paymentMonth,
            String employeeCode,
            String policyNumber,
            String commissionCode) {

        return payByPolicyRepository.search(paymentMonth, employeeCode, policyNumber, commissionCode);
    }

    // ──────────────────────────────────────────────────
    // 지급상세내역 - 수수료상세_사원
    // ──────────────────────────────────────────────────

    /**
     * 지급상세내역 - 업적년월 + 사원코드 기준 상세 조회
     */
    public List<CommissionDetailEmployee> findPaymentDetail(String performanceMonth, String employeeCode) {
        return commissionDetailEmployeeRepository.search(performanceMonth, null, null, employeeCode, null, null, null, null, null);
    }

    /**
     * 수수료건별리스트 - 업적년월 기준 조회 (조직 필터 포함)
     */
    public List<CommissionDetailEmployee> findCommissionList(String performanceMonth, String headquartersCode) {
        return commissionDetailEmployeeRepository.search(performanceMonth, null, headquartersCode, null, null, null, null, null, null);
    }

    // ──────────────────────────────────────────────────
    // Response 래핑 메서드
    // ──────────────────────────────────────────────────

    /**
     * 설계사별 지급수수료 - Response 래핑
     */
    public ResponsePayPaymentByItemPage searchPaymentByAgentResponse(
            String paymentMonth,
            String employeeCode,
            String commissionCode,
            int page,
            int size) {

        ResponsePayPaymentByItemPage response = new ResponsePayPaymentByItemPage();
        try {
            List<Dto1_PayPaymentByItem> dtos = searchPaymentByAgent(paymentMonth, employeeCode, commissionCode)
                    .stream().map(Dto1_PayPaymentByItem::new).toList();
            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("설계사별 지급수수료 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 증권번호별 지급수수료 - Response 래핑
     */
    public ResponsePayPaymentByPolicyPage searchPaymentByPolicyResponse(
            String paymentMonth,
            String employeeCode,
            String policyNumber,
            String commissionCode,
            int page,
            int size) {

        ResponsePayPaymentByPolicyPage response = new ResponsePayPaymentByPolicyPage();
        try {
            List<Dto1_PayPaymentByPolicy> dtos = searchPaymentByPolicy(paymentMonth, employeeCode, policyNumber, commissionCode)
                    .stream().map(Dto1_PayPaymentByPolicy::new).toList();
            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("증권번호별 지급수수료 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 지급상세내역(표준) - 다중 필터 지원
     * 조직필터: 마감 스냅샷 + hq 합집합 → 사원코드 IN 쿼리 (DB 레벨)
     */
    public ResponseCommissionDetailEmployeePage findPaymentDetailResponse(
            String performanceMonth, String performanceMonthTo,
            String storeCode, String employeeCode,
            String policyNumber, String contractType, String insuranceTypeCode,
            String insuranceCompanyCode, String commissionType,
            int page, int size) {

        ResponseCommissionDetailEmployeePage response = new ResponseCommissionDetailEmployeePage();
        try {
            long t0 = System.currentTimeMillis();
            if (!StringUtils.hasText(performanceMonth)) {
                response.setResult(true);
                response.setMessage("업적년월을 입력하세요");
                response.setContent(Collections.emptyList());
                response.setTotalElements(0);
                return response;
            }

            // effective filter values
            String effCommType = StringUtils.hasText(commissionType) ? commissionType : null;
            String effContractType = StringUtils.hasText(contractType) ? contractType : null;
            String effInsCompany = StringUtils.hasText(insuranceCompanyCode) ? insuranceCompanyCode : null;
            String effInsType = StringUtils.hasText(insuranceTypeCode) ? insuranceTypeCode : null;
            String effPolicy = StringUtils.hasText(policyNumber) ? policyNumber : null;
            String effMonthTo = StringUtils.hasText(performanceMonthTo) ? performanceMonthTo : null;

            // 조직 필터 최적화: 사원 수 ≤ CHUNK_SIZE → 사원코드 IN절, 초과 → headquartersCode eq
            // 수수료는 퇴직사원도 포함 (MegaNet 동일)
            List<CommissionDetailEmployee> all;
            if (StringUtils.hasText(storeCode)) {
                Set<String> empCodes = closingDataCacheService.getOrgEmployeeCodes(storeCode, true);
                if (StringUtils.hasText(employeeCode)) {
                    empCodes = empCodes.contains(employeeCode) ? Set.of(employeeCode) : Collections.emptySet();
                }
                if (empCodes.isEmpty()) {
                    response.setResult(true);
                    response.setMessage("해당 조직에 사원이 없습니다");
                    response.setContent(Collections.emptyList());
                    response.setTotalElements(0);
                    return response;
                }
                if (empCodes.size() <= 2000) {
                    // 소규모 조직: 사원코드 IN절 1청크로 빠르게
                    all = commissionDetailEmployeeRepository.searchByEmployeeCodes(
                            performanceMonth, effMonthTo, empCodes,
                            effInsCompany, effInsType, effPolicy,
                            effCommType, effContractType);
                } else {
                    // 대규모/루트 조직: 하위 점포코드 IN절 (headquartersCode eq 단건은 하위조직 누락)
                    Set<String> storeCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
                    if (StringUtils.hasText(employeeCode)) {
                        // 사원코드 지정 시: 사원코드 1건 IN으로 축소
                        all = commissionDetailEmployeeRepository.searchByEmployeeCodes(
                                performanceMonth, effMonthTo, Set.of(employeeCode),
                                effInsCompany, effInsType, effPolicy,
                                effCommType, effContractType);
                    } else {
                        all = commissionDetailEmployeeRepository.searchByHqCodes(
                                performanceMonth, effMonthTo, storeCodes,
                                effInsCompany, effInsType, effPolicy,
                                effCommType, effContractType);
                    }
                }
            } else if (StringUtils.hasText(employeeCode) || StringUtils.hasText(policyNumber)
                    || StringUtils.hasText(insuranceCompanyCode)) {
                all = commissionDetailEmployeeRepository.search(
                        performanceMonth, effMonthTo, null,
                        StringUtils.hasText(employeeCode) ? employeeCode : null,
                        effInsCompany, effInsType, effPolicy,
                        effCommType, effContractType);
            } else {
                response.setResult(false);
                response.setMessage("조직, 사원코드, 증권번호, 보험사 중 하나 이상 필터를 지정하세요");
                response.setContent(Collections.emptyList());
                response.setTotalElements(0);
                return response;
            }

            long t1 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-STD] DB조회: {}ms, {}건", t1 - t0, all.size());

            // 4) FC행 + 관리자OV 합치기 (MegaNet 방식)
            // commissionType 지정 시 (detail grid): merge 건너뛰고 raw 행 반환
            List<Dto1_CommissionDetailEmployee> dtos;
            if (StringUtils.hasText(commissionType)) {
                dtos = all.stream().map(Dto1_CommissionDetailEmployee::new).collect(Collectors.toList());
            } else {
                dtos = mergeManagerOvIntoFcRows(all);
            }

            long t2 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-STD] merge후: {}ms, FC={}건", t2 - t1, dtos.size());

            // 5) 사원명/조직명/관리자명/공유율 enrichment
            enrichDetailEmployeeNames(dtos);
            if (!StringUtils.hasText(commissionType)) {
                enrichManagerNames(dtos);
            }
            enrichShareRate(dtos);

            long t3 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-STD] enrichment후: {}ms", t3 - t2);

            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("지급상세내역 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 마감 스냅샷 기반 사원코드 조회 — ClosingDataCacheService 위임
     */
    private Set<String> getSnapshotEmpCodes(String storeCode, String performanceMonth) {
        if (!StringUtils.hasText(storeCode) || !StringUtils.hasText(performanceMonth)) return null;
        Set<String> result = closingDataCacheService.getOrgEmployeeCodesForMonth(storeCode, performanceMonth, true);
        return result.isEmpty() ? null : result;
    }

    /**
     * FC행에 관리자OV를 컬럼으로 합치기 (MegaNet 방식)
     * - FC행 (수수료구분='FC'): 메인 행으로 유지
     * - 관리자행 (수수료구분='관리자'): 같은 증권번호+업적년월의 FC행에 OV 컬럼으로 합침
     * - 수수료명으로 관리자 종류 판별: 본부장수수료, 지점장수수료, 센터장수수료, 팀장수수료, 유치수수료
     */
    private List<Dto1_CommissionDetailEmployee> mergeManagerOvIntoFcRows(List<CommissionDetailEmployee> all) {
        // FC행과 관리자행 분리
        List<CommissionDetailEmployee> fcRows = new ArrayList<>();
        // 관리자행: key = 제휴사|증권번호|업적년월
        Map<String, List<CommissionDetailEmployee>> mgrMap = new HashMap<>();

        for (CommissionDetailEmployee e : all) {
            if ("관리자".equals(e.getCommissionType())) {
                String key = e.getPartnerCompany() + "|" + e.getPolicyNumber() + "|" + e.getPerformanceMonth();
                mgrMap.computeIfAbsent(key, k -> new ArrayList<>()).add(e);
            } else {
                fcRows.add(e);
            }
        }

        // FC행을 DTO로 변환 후 관리자OV 합치기
        List<Dto1_CommissionDetailEmployee> result = new ArrayList<>();
        for (CommissionDetailEmployee fc : fcRows) {
            Dto1_CommissionDetailEmployee dto = new Dto1_CommissionDetailEmployee(fc);
            String key = fc.getPartnerCompany() + "|" + fc.getPolicyNumber() + "|" + fc.getPerformanceMonth();
            List<CommissionDetailEmployee> mgrs = mgrMap.get(key);
            if (mgrs != null) {
                for (CommissionDetailEmployee mgr : mgrs) {
                    String name = mgr.getCommissionName();
                    if (name == null) continue;
                    if (name.contains("본부장")) {
                        dto.setHeadquartersLeaderCode(mgr.getEmployeeCode());
                        dto.setHeadquartersLeaderOvAmount(mgr.getPaymentAmount());
                        dto.setHeadquartersLeaderOvRate(mgr.getPaymentRate());
                        dto.setHeadquartersLeaderBaseRate(mgr.getBasePaymentRate());
                    } else if (name.contains("지점장")) {
                        dto.setBranchLeaderCode(mgr.getEmployeeCode());
                        dto.setBranchLeaderOvAmount(mgr.getPaymentAmount());
                        dto.setBranchLeaderOvRate(mgr.getPaymentRate());
                        dto.setBranchLeaderBaseRate(mgr.getBasePaymentRate());
                    } else if (name.contains("센터장")) {
                        dto.setCenterLeaderCode(mgr.getEmployeeCode());
                        dto.setCenterLeaderOvAmount(mgr.getPaymentAmount());
                        dto.setCenterLeaderBaseRate(mgr.getBasePaymentRate());
                    } else if (name.contains("팀장")) {
                        dto.setTeamLeaderCode(mgr.getEmployeeCode());
                        dto.setTeamLeaderOvAmount(mgr.getPaymentAmount());
                        dto.setTeamLeaderOvRate(mgr.getPaymentRate());
                        dto.setTeamLeaderBaseRate(mgr.getBasePaymentRate());
                    } else if (name.contains("유치")) {
                        dto.setRecruiterCode(mgr.getEmployeeCode());
                        dto.setRecruiterOvAmount(mgr.getPaymentAmount());
                        dto.setRecruiterOvRate(mgr.getPaymentRate());
                    }
                }
            }
            result.add(dto);
        }
        return result;
    }

    /**
     * 수수료건별리스트 - Response 래핑
     */
    public ResponseCommissionDetailEmployeePage findCommissionListResponse(
            String performanceMonth, String headquartersCode,
            String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode,
            int page, int size) {
        ResponseCommissionDetailEmployeePage response = new ResponseCommissionDetailEmployeePage();
        try {
            String effPolicy = StringUtils.hasText(policyNumber) ? policyNumber : null;
            String effEmployee = StringUtils.hasText(employeeCode) ? employeeCode : null;

            String effInsCompany = StringUtils.hasText(insuranceCompanyCode) ? insuranceCompanyCode : null;
            String effInsType = StringUtils.hasText(insuranceTypeCode) ? insuranceTypeCode : null;

            // 조직 필터 최적화: 사원 수 ≤ CHUNK_SIZE → 사원코드 IN절, 초과 → headquartersCode eq
            // 수수료는 퇴직사원도 포함 (MegaNet 동일)
            List<CommissionDetailEmployee> all;
            if (StringUtils.hasText(headquartersCode)) {
                Set<String> empCodes = closingDataCacheService.getOrgEmployeeCodes(headquartersCode, true);
                if (effEmployee != null) {
                    empCodes = empCodes.contains(effEmployee) ? Set.of(effEmployee) : Collections.emptySet();
                }
                if (empCodes.isEmpty()) {
                    response.setResult(true);
                    response.setMessage("해당 조직에 사원이 없습니다");
                    response.setContent(Collections.emptyList());
                    response.setTotalElements(0);
                    return response;
                }
                if (empCodes.size() <= 2000) {
                    all = commissionDetailEmployeeRepository.searchByEmployeeCodes(
                            performanceMonth, null, empCodes,
                            effInsCompany, effInsType, effPolicy,
                            null, null);
                } else {
                    // 대규모/루트 조직: 하위 점포코드 IN절
                    Set<String> storeCodes = closingDataCacheService.getOrgStoreCodes(headquartersCode);
                    if (effEmployee != null) {
                        all = commissionDetailEmployeeRepository.searchByEmployeeCodes(
                                performanceMonth, null, Set.of(effEmployee),
                                effInsCompany, effInsType, effPolicy,
                                null, null);
                    } else {
                        all = commissionDetailEmployeeRepository.searchByHqCodes(
                                performanceMonth, null, storeCodes,
                                effInsCompany, effInsType, effPolicy,
                                null, null);
                    }
                }
            } else if (StringUtils.hasText(insuranceCompanyCode) || effEmployee != null || effPolicy != null) {
                all = commissionDetailEmployeeRepository.search(
                        performanceMonth, null, null,
                        effEmployee, effInsCompany, effInsType,
                        effPolicy, null, null);
            } else {
                response.setResult(false);
                response.setMessage("조직 또는 보험사 필터를 지정하세요");
                response.setContent(Collections.emptyList());
                response.setTotalElements(0);
                return response;
            }

            // FC행 + 관리자OV 합치기
            List<Dto1_CommissionDetailEmployee> dtos = mergeManagerOvIntoFcRows(all);

            // 사원명/조직명/관리자명/공유율 enrichment
            enrichDetailEmployeeNames(dtos);
            enrichManagerNames(dtos);
            enrichShareRate(dtos);

            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("수수료건별리스트 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    private void enrichDetailEmployeeNames(List<Dto1_CommissionDetailEmployee> dtos) {
        if (dtos.isEmpty()) return;
        for (Dto1_CommissionDetailEmployee dto : dtos) {
            SyClosingEmployeeMaster emp = closingDataCacheService.getEmployee(dto.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setHeadquartersName(emp.getBusinessUnitName());  // 사업단명
                dto.setBranchName(emp.getHeadquartersName());        // 본부명
                dto.setSubBranchName(emp.getSubBranchName());        // 지점명
                dto.setCenterName(emp.getName());                    // 센터명
                dto.setTeamName(emp.getTeamName());                  // 팀명
                dto.setPositionName(emp.getPositionGradeName());
                dto.setEmploymentStatus("F".equals(emp.getResignedYn()) ? "재직" : "퇴직");
            }
        }
    }

    /**
     * 관리자(팀장/센터장/지점장/본부장/유치자) 이름 enrichment — 인메모리 캐시
     */
    private void enrichManagerNames(List<Dto1_CommissionDetailEmployee> dtos) {
        if (dtos.isEmpty()) return;
        for (Dto1_CommissionDetailEmployee dto : dtos) {
            SyClosingEmployeeMaster m;
            m = closingDataCacheService.getEmployee(dto.getTeamLeaderCode());
            if (m != null) dto.setTeamLeaderName(m.getEmployeeName());
            m = closingDataCacheService.getEmployee(dto.getCenterLeaderCode());
            if (m != null) dto.setCenterLeaderName(m.getEmployeeName());
            m = closingDataCacheService.getEmployee(dto.getBranchLeaderCode());
            if (m != null) dto.setBranchLeaderName(m.getEmployeeName());
            m = closingDataCacheService.getEmployee(dto.getHeadquartersLeaderCode());
            if (m != null) dto.setHeadquartersLeaderName(m.getEmployeeName());
            m = closingDataCacheService.getEmployee(dto.getRecruiterCode());
            if (m != null) dto.setRecruiterName(m.getEmployeeName());
        }
    }

    /**
     * 공유율 enrichment - 수수료공유자 전체 조회 + HashMap 매핑
     * 수수료공유자 테이블은 ~57K건으로 소량 → 전체 1회 조회(0.3s)가 증권번호 IN절 N청크(N×11s)보다 훨씬 빠름
     */
    private void enrichShareRate(List<Dto1_CommissionDetailEmployee> dtos) {
        if (dtos.isEmpty()) return;
        long st0 = System.currentTimeMillis();

        // 수수료공유자 전체 조회 → HashMap
        Map<String, BigDecimal> shareMap = new HashMap<>();
        commissionShareHolderRepository.findAll()
                .forEach(sh -> {
                    String key = sh.getPolicyNumber() + "|" + sh.getEmployeeCode();
                    shareMap.put(key, sh.getShareRate());
                });
        long st1 = System.currentTimeMillis();

        for (Dto1_CommissionDetailEmployee dto : dtos) {
            String key = dto.getPolicyNumber() + "|" + dto.getEmployeeCode();
            BigDecimal rate = shareMap.get(key);
            if (rate != null) {
                dto.setShareRate(rate.toPlainString());
            }
        }
        log.info("[PERF-SHARE] 전체조회: {}ms, 공유율{}건, DTO{}건", st1 - st0, shareMap.size(), dtos.size());
    }
}
