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
import com.appdoggaebi.megaliferootback.commission.repository.CommissionDetailEmployeeRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayPaymentCommissionONameByItemRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayPaymentCommissionPolicyNumber2ByItemRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionPaymentService {

    private final PayPaymentCommissionONameByItemRepository payByNameRepository;
    private final PayPaymentCommissionPolicyNumber2ByItemRepository payByPolicyRepository;
    private final CommissionDetailEmployeeRepository commissionDetailEmployeeRepository;
    private final SyClosingStoreMasterRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

    // ──────────────────────────────────────────────────
    // 지급수수료(설계사별) - Pay_지급수수료_인명별항목
    // ──────────────────────────────────────────────────

    /**
     * 설계사별 지급수수료 - 지급년월 기준 조회
     */
    public List<PayPaymentCommissionONameByItem> findPaymentByAgent(String paymentMonth) {
        return payByNameRepository.findByPayment(paymentMonth);
    }

    /**
     * 설계사별 지급수수료 - 지급년월 + 사원코드 기준 조회
     */
    public List<PayPaymentCommissionONameByItem> findPaymentByAgentAndEmployee(String paymentMonth, String employeeCode) {
        return payByNameRepository.findByPaymentAndEmployeeCode(paymentMonth, employeeCode);
    }

    /**
     * 설계사별 지급수수료 - 사원코드 기준 조회
     */
    public List<PayPaymentCommissionONameByItem> findPaymentByEmployeeCode(String employeeCode) {
        return payByNameRepository.findByEmployeeCode(employeeCode);
    }

    /**
     * 설계사별 지급수수료 - 지급년월 + 수수료코드 기준 조회
     */
    public List<PayPaymentCommissionONameByItem> findPaymentByAgentAndCommissionCode(String paymentMonth, String commissionCode) {
        return payByNameRepository.findByPaymentAndCommissionCode(paymentMonth, commissionCode);
    }

    /**
     * 설계사별 지급수수료 - 필터 조건에 따른 동적 조회
     */
    public List<PayPaymentCommissionONameByItem> searchPaymentByAgent(
            String paymentMonth,
            String employeeCode,
            String commissionCode) {

        if (paymentMonth != null && employeeCode != null) {
            return payByNameRepository.findByPaymentAndEmployeeCode(paymentMonth, employeeCode);
        }
        if (paymentMonth != null && commissionCode != null) {
            return payByNameRepository.findByPaymentAndCommissionCode(paymentMonth, commissionCode);
        }
        if (paymentMonth != null) {
            return payByNameRepository.findByPayment(paymentMonth);
        }
        if (employeeCode != null) {
            return payByNameRepository.findByEmployeeCode(employeeCode);
        }
        return payByNameRepository.findAll();
    }

    // ──────────────────────────────────────────────────
    // 지급수수료(증번별) - Pay_지급수수료_증권번호별항목
    // ──────────────────────────────────────────────────

    /**
     * 증권번호별 지급수수료 - 지급년월 기준 조회
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> findPaymentByPolicy(String paymentMonth) {
        return payByPolicyRepository.findByPayment(paymentMonth);
    }

    /**
     * 증권번호별 지급수수료 - 지급년월 + 사원코드 기준 조회
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> findPaymentByPolicyAndEmployee(String paymentMonth, String employeeCode) {
        return payByPolicyRepository.findByPaymentAndEmployeeCode(paymentMonth, employeeCode);
    }

    /**
     * 증권번호별 지급수수료 - 지급년월 + 증권번호 기준 조회
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> findPaymentByPolicyNumber(String paymentMonth, String policyNumber) {
        return payByPolicyRepository.findByPaymentAndPolicyNumber(paymentMonth, policyNumber);
    }

    /**
     * 증권번호별 지급수수료 - 필터 조건에 따른 동적 조회
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> searchPaymentByPolicy(
            String paymentMonth,
            String employeeCode,
            String policyNumber,
            String commissionCode) {

        if (paymentMonth != null && policyNumber != null) {
            return payByPolicyRepository.findByPaymentAndPolicyNumber(paymentMonth, policyNumber);
        }
        if (paymentMonth != null && employeeCode != null) {
            return payByPolicyRepository.findByPaymentAndEmployeeCode(paymentMonth, employeeCode);
        }
        if (paymentMonth != null && commissionCode != null) {
            return payByPolicyRepository.findByPaymentAndCommissionCode(paymentMonth, commissionCode);
        }
        if (paymentMonth != null) {
            return payByPolicyRepository.findByPayment(paymentMonth);
        }
        if (employeeCode != null) {
            return payByPolicyRepository.findByEmployeeCode(employeeCode);
        }
        return payByPolicyRepository.findAll();
    }

    // ──────────────────────────────────────────────────
    // 지급상세내역 - 수수료상세_사원
    // ──────────────────────────────────────────────────

    /**
     * 지급상세내역 - 업적년월 + 사원코드 기준 상세 조회
     */
    public List<CommissionDetailEmployee> findPaymentDetail(String performanceMonth, String employeeCode) {
        return commissionDetailEmployeeRepository.findByPerformanceMonthAndEmployeeCode(performanceMonth, employeeCode);
    }

    /**
     * 수수료건별리스트 - 업적년월 기준 조회 (조직 필터 포함)
     */
    public List<CommissionDetailEmployee> findCommissionList(String performanceMonth, String headquartersCode) {
        if (headquartersCode != null) {
            return commissionDetailEmployeeRepository.findByPerformanceMonthAndHeadquartersCode(performanceMonth, headquartersCode);
        }
        return commissionDetailEmployeeRepository.findByPerformanceMonth(performanceMonth);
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
            String insuranceCompanyCode, int page, int size) {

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

            // 1) 조직필터: 수수료상세_사원.본부코드 = storeCode (직접 DB 쿼리)
            List<CommissionDetailEmployee> all;
            if (StringUtils.hasText(storeCode)) {
                long qt0 = System.currentTimeMillis();
                all = commissionDetailEmployeeRepository
                        .findByPerformanceMonthAndHeadquartersCode(performanceMonth, storeCode);
                log.info("[PERF-DETAIL-STD] 조직필터(hq={}): {}ms, {}건", storeCode, System.currentTimeMillis() - qt0, all.size());
            } else if (StringUtils.hasText(employeeCode)) {
                all = commissionDetailEmployeeRepository.findByPerformanceMonthAndEmployeeCode(performanceMonth, employeeCode);
            } else {
                all = commissionDetailEmployeeRepository.findByPerformanceMonth(performanceMonth);
            }

            // 2) 추가 필터 (stream 레벨)
            if (StringUtils.hasText(employeeCode) && StringUtils.hasText(storeCode)) {
                all = all.stream().filter(e -> employeeCode.equals(e.getEmployeeCode())).collect(Collectors.toList());
            }
            if (StringUtils.hasText(policyNumber)) {
                all = all.stream().filter(e -> policyNumber.equals(e.getPolicyNumber())).collect(Collectors.toList());
            }
            if (StringUtils.hasText(insuranceCompanyCode)) {
                all = all.stream().filter(e -> insuranceCompanyCode.equals(e.getPartnerCompany()))
                        .collect(Collectors.toList());
            } else if (StringUtils.hasText(insuranceTypeCode)) {
                all = all.stream().filter(e -> {
                    String pc = e.getPartnerCompany();
                    if (pc == null) return false;
                    if ("life".equals(insuranceTypeCode)) return pc.startsWith("ISR1");
                    if ("nonlife".equals(insuranceTypeCode)) return pc.startsWith("ISR2");
                    return true;
                }).collect(Collectors.toList());
            }

            long t1 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-STD] 필터후: {}ms, {}건", t1 - t0, all.size());

            // 4) FC행 + 관리자OV 합치기 (MegaNet 방식)
            List<Dto1_CommissionDetailEmployee> dtos = mergeManagerOvIntoFcRows(all);

            long t2 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-STD] merge후: {}ms, FC={}건", t2 - t1, dtos.size());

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
     * 마감 스냅샷 기반 사원코드 조회
     */
    private Set<String> getSnapshotEmpCodes(String storeCode, String performanceMonth) {
        if (!StringUtils.hasText(storeCode) || !StringUtils.hasText(performanceMonth)) return null;

        List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.findByPerformanceMonth(performanceMonth);
        if (closingStores.isEmpty()) return null;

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
            String cur = queue.poll();
            if (!descendants.add(cur)) continue;
            for (Map.Entry<String, String> entry : storeToParent.entrySet()) {
                if (cur.equals(entry.getValue()) && !descendants.contains(entry.getKey())) {
                    queue.add(entry.getKey());
                }
            }
        }

        if (descendants.isEmpty()) return null;

        List<SyClosingEmployeeMaster> employees =
                syClosingEmployeeMasterRepository.findByPerformanceMonthAndDirectStoreCodeIn(performanceMonth, descendants);
        if (employees.isEmpty()) return null;

        return employees.stream()
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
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
            int page, int size) {
        ResponseCommissionDetailEmployeePage response = new ResponseCommissionDetailEmployeePage();
        try {
            List<CommissionDetailEmployee> all = findCommissionList(performanceMonth, headquartersCode);

            // 보험사 필터
            if (StringUtils.hasText(insuranceCompanyCode)) {
                all = all.stream().filter(e -> insuranceCompanyCode.equals(e.getPartnerCompany()))
                        .collect(Collectors.toList());
            } else if (StringUtils.hasText(insuranceTypeCode)) {
                all = all.stream().filter(e -> {
                    String pc = e.getPartnerCompany();
                    if (pc == null) return false;
                    if ("life".equals(insuranceTypeCode)) return pc.startsWith("ISR1");
                    if ("nonlife".equals(insuranceTypeCode)) return pc.startsWith("ISR2");
                    return true;
                }).collect(Collectors.toList());
            }

            // FC행 + 관리자OV 합치기
            List<Dto1_CommissionDetailEmployee> dtos = mergeManagerOvIntoFcRows(all);

            // 사원명/조직명 enrichment
            enrichDetailEmployeeNames(dtos);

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
        String latestMonth = syClosingEmployeeMasterRepository.findMaxPerformanceMonth();
        if (latestMonth == null) latestMonth = "202604";
        Set<String> empCodes = dtos.stream()
                .map(Dto1_CommissionDetailEmployee::getEmployeeCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        List<String> codeList = new ArrayList<>(empCodes);
        Map<String, SyClosingEmployeeMaster> empMap = new HashMap<>();
        for (int i = 0; i < codeList.size(); i += 2000) {
            List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
            syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(latestMonth, chunk)
                    .forEach(e -> empMap.put(e.getEmployeeCode(), e));
        }
        for (Dto1_CommissionDetailEmployee dto : dtos) {
            SyClosingEmployeeMaster emp = empMap.get(dto.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setHeadquartersName(emp.getHeadquartersName());
                dto.setBranchName(emp.getSubBranchName());
                dto.setSubBranchName(emp.getSubBranchName());
                dto.setCenterName(emp.getName());
                dto.setTeamName(emp.getTeamName());
                dto.setPositionName(emp.getPositionGradeName());
                dto.setEmploymentStatus("F".equals(emp.getResignedYn()) ? "재직" : "퇴직");
            }
        }
    }
}
