package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionApiResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionPaymentListRowResponse;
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
import com.appdoggaebi.megaliferootback.commission.repository.TransferFundSummaryQdslRepository;
import com.querydsl.core.Tuple;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPolicyNumberCommission.payPolicyNumberCommission;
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
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionPaymentService {

    private final PayPaymentCommissionONameByItemQdslRepository payByNameRepository;
    private final com.appdoggaebi.megaliferootback.commission.repository.PaymentByAgentQdslRepository paymentByAgentRepository;
    private final PayPaymentCommissionPolicyNumber2ByItemQdslRepository payByPolicyRepository;
    private final CommissionDetailEmployeeQdslRepository commissionDetailEmployeeRepository;
    private final CommissionShareHolderQdslRepository commissionShareHolderRepository;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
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
     * 지급수수료설계사별현황 - SP P_지급_수수료현황_사원 기준 Response 래핑.
     * <p>
     * 메인 = 지급_사업단계약업로드 INNER JOIN 사원마스터V, 수수료 피벗 = 수수료상세_사원.
     * 보험사명은 insurerNameMap(SY_HRCODE IS01) 으로 enrichment. 정렬: 센터명(레포지토리).
     */
    public com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePaymentByAgentPage searchPaymentByAgentStatusResponse(
            String performanceMonth, String businessUnitCode,
            String headquartersCode, String subBranchCode,
            String centerCode, String teamCode,
            String employeeCode, String inquiryGrade,
            int page, int size) {

        var response = new com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePaymentByAgentPage();
        try {
            if (!StringUtils.hasText(performanceMonth) || !StringUtils.hasText(businessUnitCode)) {
                response.setResult(true);
                response.setMessage("업적년월과 사업단을 선택하세요");
                response.setContent(Collections.emptyList());
                response.setTotalElements(0);
                return response;
            }

            List<com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_PaymentByAgent> dtos =
                    paymentByAgentRepository.search(
                            performanceMonth, businessUnitCode,
                            emptyToNull(headquartersCode), emptyToNull(subBranchCode),
                            emptyToNull(centerCode), emptyToNull(teamCode),
                            emptyToNull(employeeCode), emptyToNull(inquiryGrade));

            // 보험사명 enrichment (SY_HRCODE IS01)
            Map<String, String> insurerNameMap = closingDataCacheService.getInsurerNameMap();
            for (var dto : dtos) {
                String code = dto.getInsuranceCompanyName(); // 레포지토리에서 코드 보관
                dto.setInsuranceCompanyName(code != null ? insurerNameMap.getOrDefault(code, code) : "");
            }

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
        } catch (Exception ex) {
            log.error("지급수수료설계사별현황 조회 실패", ex);
            response.setResult(false);
            response.setMessage(ex.getMessage());
        }
        return response;
    }

    private static String emptyToNull(String s) {
        return StringUtils.hasText(s) ? s : null;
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
            String storeCode,
            String headquartersCode, String branchCode, String subBranchCode,
            String centerCode, String teamCode,
            String employeeCode,
            String policyNumber, String contractType, String insuranceTypeCode,
            String insuranceCompanyCode, String commissionType,
            String excludeRetired,
            int page, int size) {

        ResponseCommissionDetailEmployeePage response = new ResponseCommissionDetailEmployeePage();
        try {
            long t0 = System.currentTimeMillis();
            // 증번별 상세 조회 시 업적년월 없이 호출 가능
            if (!StringUtils.hasText(performanceMonth) && !StringUtils.hasText(policyNumber)) {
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

            // SP P_수수료상세검색_표준 방식: 본부/지사/지점/센터/팀 각각 별도 WHERE
            List<CommissionDetailEmployee> all = commissionDetailEmployeeRepository.search(
                    performanceMonth, effMonthTo,
                    StringUtils.hasText(storeCode) ? storeCode : null,
                    headquartersCode, branchCode, subBranchCode, centerCode, teamCode,
                    StringUtils.hasText(employeeCode) ? employeeCode : null,
                    effInsCompany, effInsType, effPolicy,
                    effCommType, effContractType);

            long t1 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-STD] DB조회: {}ms, {}건", t1 - t0, all.size());

            // 4) FC행 + 관리자OV 합치기 (MegaNet 방식)
            // 증번 상세 조회 또는 commissionType 지정 시: merge 건너뛰고 raw 행 반환
            boolean isDetailMode = StringUtils.hasText(policyNumber) && !StringUtils.hasText(performanceMonth);
            List<Dto1_CommissionDetailEmployee> dtos;
            if (isDetailMode || StringUtils.hasText(commissionType)) {
                dtos = all.stream().map(Dto1_CommissionDetailEmployee::new).collect(Collectors.toList());
            } else {
                dtos = mergeManagerOvIntoFcRows(all);
            }

            long t2 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-STD] merge후: {}ms, FC={}건", t2 - t1, dtos.size());

            // 5) 사원명/조직명/관리자명/수금사원/공유율/보험사구분 enrichment
            enrichDetailEmployeeNames(dtos);
            if (!StringUtils.hasText(commissionType)) {
                enrichManagerNames(dtos);
            }
            enrichCollectionEmployeeNames(dtos);
            enrichInsurerType(dtos);
            enrichShareRate(dtos);

            // SP: 선지급수수료는 납입보험료/환산보험료 = 0으로 표시
            // (초회수수료와 선지급수수료가 동시 발생 시 이중 합계 방지)
            for (Dto1_CommissionDetailEmployee dto : dtos) {
                if ("선지급수수료".equals(dto.getCommissionName())) {
                    dto.setPaidPremium(0L);
                    dto.setConvertedPremium(0L);
                }
            }

            // SP: @퇴직자여부='Y' → 재직구분='퇴직' 제외 (SY_마감_사원마스터 기준)
            if ("Y".equals(excludeRetired)) {
                dtos.removeIf(dto -> "퇴직".equals(dto.getEmploymentStatus()));
            }

            long t3 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-STD] enrichment+필터후: {}ms", t3 - t2);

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
     * SP P_수수료상세검색_표준 기준: FC행에 OV를 컬럼으로 합치기
     * <p>
     * SP 로직:
     * 1) #수수료상세_사원: GROUP BY 후 모든 행 저장
     * 2) #상세_사원: (수수료구분='FC') OR (수금사원코드='') 행만 추출 → 최종 결과행
     * 3) #수수료상세_OVR: 수수료구분<>'FC' 행 → 증권번호+수금사원코드 매칭으로 FC행에 UPDATE
     *    - 관리자/팀장 + 수수료명 IN (팀장수수료,팀장수수료_선지급,...) → 팀장OV
     *    - 관리자 + 수수료명 IN (센터장수수료,...) → 센터장OV
     *    - 관리자/지점장 + 수수료명 IN (지점장수수료,...) → 지점장OV
     *    - 관리자/지사장 + 수수료명 IN (지사장수수료,...) → 지사장OV
     *    - 관리자/본부장 + 수수료명 IN (본부장수수료,...) → 본부장OV
     *    - 관리자 + 수수료명 IN (유치수수료,...) → 유치자OV
     */
    private List<Dto1_CommissionDetailEmployee> mergeManagerOvIntoFcRows(List<CommissionDetailEmployee> all) {
        // SP 기준: FC행 + 수금사원코드 빈값 행만 최종 결과
        List<CommissionDetailEmployee> fcRows = new ArrayList<>();
        // OV행: 수수료구분<>'FC' AND 수금사원코드<>'' → OV 컬럼으로 합침
        // SP key: 증권번호|제휴사|수금사원코드|업적년월|회차|납입방법
        Map<String, List<CommissionDetailEmployee>> ovrMap = new HashMap<>();

        for (CommissionDetailEmployee e : all) {
            String commType = e.getCommissionType();
            String collEmp = e.getCollectionEmployeeCode();
            boolean isFc = "FC".equals(commType);
            boolean emptyCollEmp = (collEmp == null || collEmp.isEmpty());

            if (isFc || emptyCollEmp) {
                // SP: #상세_사원에 넣는 행 (최종 결과행)
                fcRows.add(e);
            } else {
                // SP: #수수료상세_OVR에 넣는 행 (OV 컬럼으로 합쳐질 행)
                // SP JOIN key: 증권번호+제휴사+수금사원코드+업적년월+회차+납입방법
                String key = e.getPolicyNumber() + "|" + e.getPartnerCompany() + "|"
                        + e.getCollectionEmployeeCode() + "|" + e.getPerformanceMonth()
                        + "|" + e.getInstallment() + "|" + nvl(e.getPaymentMethod());
                ovrMap.computeIfAbsent(key, k -> new ArrayList<>()).add(e);
            }
        }

        // FC행을 DTO로 변환 후 OV 컬럼 합치기
        // SP: INNER JOIN #수수료상세_OVR ON 증권번호+제휴사+사원코드=수금사원코드+업적년월+회차+납입방법
        // FC행 key set: 매칭 확인용
        Set<String> fcKeySet = new HashSet<>();
        List<Dto1_CommissionDetailEmployee> result = new ArrayList<>();
        for (CommissionDetailEmployee fc : fcRows) {
            Dto1_CommissionDetailEmployee dto = new Dto1_CommissionDetailEmployee(fc);
            String key = fc.getPolicyNumber() + "|" + fc.getPartnerCompany() + "|"
                    + fc.getEmployeeCode() + "|" + fc.getPerformanceMonth()
                    + "|" + fc.getInstallment() + "|" + nvl(fc.getPaymentMethod());
            fcKeySet.add(key);
            List<CommissionDetailEmployee> ovrs = ovrMap.get(key);
            if (ovrs != null) {
                for (CommissionDetailEmployee ovr : ovrs) {
                    applyOvToDto(dto, ovr);
                }
            }
            result.add(dto);
        }

        // SP Step 3: FC가 없는 OV행에 대해 보충 FC행 생성
        // SP: INSERT #상세_사원 ... FROM #수수료상세_OV A LEFT JOIN #상세_사원 B
        //     ON A.증권번호=B.증권번호 AND ... WHERE B.증권번호 IS NULL
        // → 수금사원코드를 사원코드로 하여 새 FC행 생성
        for (Map.Entry<String, List<CommissionDetailEmployee>> entry : ovrMap.entrySet()) {
            if (!fcKeySet.contains(entry.getKey())) {
                // 이 OV 그룹에 매칭되는 FC행이 없음 → 보충 FC행 생성
                // 첫 번째 OV행의 정보로 기본 FC행 구성 (SP: A.수금사원코드 AS 사원코드)
                CommissionDetailEmployee firstOv = entry.getValue().get(0);
                Dto1_CommissionDetailEmployee supplement = new Dto1_CommissionDetailEmployee(firstOv);
                // SP: 사원코드 = 수금사원코드, 지급율=0, 기본지급율=0, FC지급액=0
                supplement.setEmployeeCode(firstOv.getCollectionEmployeeCode());
                supplement.setCommissionType("FC");
                supplement.setPaymentRate(null);
                supplement.setBasePaymentRate(null);
                supplement.setPaymentAmount(0L);
                // OV 합치기
                for (CommissionDetailEmployee ovr : entry.getValue()) {
                    applyOvToDto(supplement, ovr);
                }
                result.add(supplement);
            }
        }
        return result;
    }

    private static String nvl(String s) { return s != null ? s : ""; }

    /**
     * SP OV UPDATE 규칙에 따라 DTO에 OV 컬럼 설정
     */
    private void applyOvToDto(Dto1_CommissionDetailEmployee dto, CommissionDetailEmployee ovr) {
        String commType = ovr.getCommissionType();
        String name = ovr.getCommissionName();
        if (name == null) return;

        // SP: 팀장 — (수수료구분 IN ('관리자','팀장')) AND (수수료명 IN ('팀장수수료','팀장수수료_선지급','팀장환수수수료','팀장(A)OVR'))
        if (("관리자".equals(commType) || "팀장".equals(commType))
                && (name.equals("팀장수수료") || name.equals("팀장수수료_선지급")
                    || name.equals("팀장환수수수료") || name.equals("팀장(A)OVR"))) {
            dto.setTeamLeaderCode(ovr.getEmployeeCode());
            dto.setTeamLeaderOvAmount(ovr.getPaymentAmount());
            dto.setTeamLeaderOvRate(ovr.getPaymentRate());
            dto.setTeamLeaderBaseRate(ovr.getBasePaymentRate());
        }
        // SP: 센터장 — (수수료구분='관리자') AND (수수료명 IN ('센터장수수료','센터장수수료_선지급','지점장A수수료'))
        else if ("관리자".equals(commType)
                && (name.equals("센터장수수료") || name.equals("센터장수수료_선지급") || name.equals("지점장A수수료"))) {
            dto.setCenterLeaderCode(ovr.getEmployeeCode());
            dto.setCenterLeaderOvAmount(ovr.getPaymentAmount());
            dto.setCenterLeaderOvRate(ovr.getPaymentRate());
            dto.setCenterLeaderBaseRate(ovr.getBasePaymentRate());
        }
        // SP: 지점장 — (수수료구분 IN ('관리자','지점장')) AND (수수료명 IN ('지점장수수료','지점장수수료_선지급','지점장환수수수료'))
        else if (("관리자".equals(commType) || "지점장".equals(commType))
                && (name.equals("지점장수수료") || name.equals("지점장수수료_선지급") || name.equals("지점장환수수수료"))) {
            dto.setBranchLeaderCode(ovr.getEmployeeCode());
            dto.setBranchLeaderOvAmount(ovr.getPaymentAmount());
            dto.setBranchLeaderOvRate(ovr.getPaymentRate());
            dto.setBranchLeaderBaseRate(ovr.getBasePaymentRate());
        }
        // SP: 지사장 — (수수료구분 IN ('관리자','지사장')) AND (수수료명 IN ('지사장수수료','지사장수수료_선지급','지사장환수수수료'))
        else if (("관리자".equals(commType) || "지사장".equals(commType))
                && (name.equals("지사장수수료") || name.equals("지사장수수료_선지급") || name.equals("지사장환수수수료"))) {
            dto.setDivisionLeaderCode(ovr.getEmployeeCode());
            dto.setDivisionLeaderOvAmount(ovr.getPaymentAmount());
            dto.setDivisionLeaderOvRate(ovr.getPaymentRate());
            dto.setDivisionLeaderBaseRate(ovr.getBasePaymentRate());
        }
        // SP: 본부장 — (수수료구분 IN ('관리자','본부장')) AND (수수료명 IN ('본부장수수료','본부장수수료_선지급','본부장환수수수료'))
        else if (("관리자".equals(commType) || "본부장".equals(commType))
                && (name.equals("본부장수수료") || name.equals("본부장수수료_선지급") || name.equals("본부장환수수수료"))) {
            dto.setHeadquartersLeaderCode(ovr.getEmployeeCode());
            dto.setHeadquartersLeaderOvAmount(ovr.getPaymentAmount());
            dto.setHeadquartersLeaderOvRate(ovr.getPaymentRate());
            dto.setHeadquartersLeaderBaseRate(ovr.getBasePaymentRate());
        }
        // SP: 유치자 — (수수료구분='관리자') AND (수수료명 IN ('유치수수료','유치수수료_선지급'))
        else if ("관리자".equals(commType)
                && (name.equals("유치수수료") || name.equals("유치수수료_선지급"))) {
            dto.setRecruiterCode(ovr.getEmployeeCode());
            dto.setRecruiterOvAmount(ovr.getPaymentAmount());
            dto.setRecruiterOvRate(ovr.getPaymentRate());
            dto.setRecruiterBaseRate(ovr.getBasePaymentRate());
        }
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

    /**
     * 수금사원 enrichment — 수금사원코드로 사원명/조직명 조회 (인메모리 캐시)
     */
    private void enrichCollectionEmployeeNames(List<Dto1_CommissionDetailEmployee> dtos) {
        if (dtos.isEmpty()) return;
        for (Dto1_CommissionDetailEmployee dto : dtos) {
            if (dto.getCollectionEmployeeCode() == null || dto.getCollectionEmployeeCode().isEmpty()) continue;
            SyClosingEmployeeMaster emp = closingDataCacheService.getEmployee(dto.getCollectionEmployeeCode());
            if (emp != null) {
                dto.setCollectionEmployeeName(emp.getEmployeeName());
                dto.setCollectionHeadquartersName(emp.getBusinessUnitName());
                dto.setCollectionBranchName(emp.getHeadquartersName());
                dto.setCollectionSubBranchName(emp.getSubBranchName());
                dto.setCollectionCenterName(emp.getName());
                dto.setCollectionTeamName(emp.getTeamName());
            }
        }
    }

    /**
     * 보험사구분 enrichment — 제휴사코드 접두사로 생보/손보 구분
     */
    private void enrichInsurerType(List<Dto1_CommissionDetailEmployee> dtos) {
        if (dtos.isEmpty()) return;
        for (Dto1_CommissionDetailEmployee dto : dtos) {
            String pc = dto.getPartnerCompany();
            if (pc != null) {
                if (pc.startsWith("ISR1")) dto.setInsurerType("생보");
                else if (pc.startsWith("ISR2")) dto.setInsurerType("손보");
            }
        }
    }

    // ══════════════════════════════════════════════════════
    // 지급상세내역 (non-표준) — SP P_수수료상세검색
    // ══════════════════════════════════════════════════════

    /**
     * 지급상세내역 — SP P_수수료상세검색 기준 raw rows
     * <p>
     * P_수수료상세검색_표준과의 차이:
     * 1) GROUP BY 없음 — 개별 행 그대로
     * 2) FC/OV merge 없음 — 관리자 행도 별도 행
     * 3) 수수료구분 제외 없음 (예외처리/시책 포함)
     * 4) 기타 사업단 수수료명 리네임 (유지수수료→계약관리수수료, 초회수수료→모집수수료)
     */
    public Map<String, Object> findPaymentDetailRawResponse(
            String performanceMonth, String performanceMonthTo,
            String storeCode,
            String headquartersCode, String branchCode,
            String subBranchCode, String centerCode, String teamCode,
            String employeeCode, String commissionName, String policyNumber,
            String insuranceTypeCode, String insuranceCompanyCode,
            int page, int size) {

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            long t0 = System.currentTimeMillis();

            if (!StringUtils.hasText(performanceMonth)) {
                response.put("result", true);
                response.put("message", "업적년월을 입력하세요");
                response.put("content", List.of());
                response.put("totalElements", 0);
                return response;
            }

            String effMonthTo = StringUtils.hasText(performanceMonthTo) ? performanceMonthTo : null;

            List<CommissionDetailEmployee> all = commissionDetailEmployeeRepository.searchRaw(
                    performanceMonth, effMonthTo,
                    StringUtils.hasText(storeCode) ? storeCode : null,
                    StringUtils.hasText(headquartersCode) ? headquartersCode : null,
                    StringUtils.hasText(branchCode) ? branchCode : null,
                    StringUtils.hasText(subBranchCode) ? subBranchCode : null,
                    StringUtils.hasText(centerCode) ? centerCode : null,
                    StringUtils.hasText(teamCode) ? teamCode : null,
                    StringUtils.hasText(employeeCode) ? employeeCode : null,
                    StringUtils.hasText(commissionName) ? commissionName : null,
                    StringUtils.hasText(policyNumber) ? policyNumber : null,
                    StringUtils.hasText(insuranceTypeCode) ? insuranceTypeCode : null,
                    StringUtils.hasText(insuranceCompanyCode) ? insuranceCompanyCode : null);

            long t1 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-RAW] DB조회: {}ms, {}건", t1 - t0, all.size());

            // SP: 기타 사업단(메가리치/메가에프 외) 수수료명 리네임
            // 메가리치=0000000003, 메가에프=0000004683
            // 기타: 유지수수료→계약관리수수료, 초회수수료→모집수수료
            boolean isMegaRich = "0000000003".equals(storeCode);
            boolean isMegaF = "0000004683".equals(storeCode);
            boolean isOther = !isMegaRich && !isMegaF && StringUtils.hasText(storeCode);

            // enrichment — cache 기반 사원명/조직명/보험사명
            var empMap = closingDataCacheService.getEmployeeMap();
            var insurerNameMap = closingDataCacheService.getInsurerNameMap();

            List<Map<String, Object>> rows = new ArrayList<>(all.size());
            for (CommissionDetailEmployee e : all) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("performanceMonth", e.getPerformanceMonth());
                // paymentMonth = 업적년월 다음달 (SP: @지급월자 = 업적년월 + 1개월)
                row.put("paymentMonth", computePaymentMonth(e.getPerformanceMonth()));
                row.put("employeeCode", e.getEmployeeCode());

                // 사원명/조직명 enrichment
                SyClosingEmployeeMaster emp = empMap.get(e.getEmployeeCode());
                row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
                row.put("headquartersCode", e.getHeadquartersCode());
                row.put("headquartersName", emp != null ? emp.getBusinessUnitName() : "");
                row.put("branchCode", e.getBranchCode());
                row.put("branchName", emp != null ? emp.getHeadquartersName() : "");
                row.put("subBranchCode", e.getSubBranchCode());
                row.put("subBranchName", emp != null ? emp.getSubBranchName() : "");
                row.put("centerCode", e.getCenterCode());
                row.put("centerName", emp != null ? emp.getName() : "");
                row.put("teamCode", e.getTeamCode());
                row.put("teamName", emp != null ? emp.getTeamName() : "");

                // 보험사명 enrichment
                String pc = e.getPartnerCompany();
                row.put("partnerCompany", pc != null ? insurerNameMap.getOrDefault(pc, pc) : "");

                // 수수료명 — 기타 사업단 리네임
                String commName = e.getCommissionName();
                if (isOther && commName != null) {
                    if ("유지수수료".equals(commName)) commName = "계약관리수수료";
                    else if ("초회수수료".equals(commName)) commName = "모집수수료";
                }
                row.put("commissionName", commName);

                row.put("policyNumber", e.getPolicyNumber());
                row.put("productName", e.getProductName());
                row.put("installment", e.getInstallment());

                // 수금사원 enrichment
                String collEmpCode = e.getCollectionEmployeeCode();
                row.put("collectionEmployeeCode", collEmpCode);
                SyClosingEmployeeMaster collEmp = (collEmpCode != null && !collEmpCode.isEmpty())
                        ? empMap.get(collEmpCode) : null;
                row.put("collectionEmployeeName", collEmp != null ? collEmp.getEmployeeName() : "");

                // 추가 필드 (SP 반환 컬럼)
                row.put("commissionType", e.getCommissionType());
                row.put("paymentType", e.getPaymentType());
                row.put("paidPremium", e.getPaidPremium());
                row.put("convertedPremium", e.getConvertedPremium());
                row.put("paymentRate", e.getPaymentRate());
                row.put("paymentAmount", e.getPaymentAmount());
                row.put("contractDate", e.getContractDate());
                row.put("contractStatus", e.getContractStatus());
                row.put("productCategory", e.getProductCategory());
                row.put("paymentMethod", e.getPaymentMethod());
                row.put("contractor", e.getContractor());

                rows.add(row);
            }

            long t2 = System.currentTimeMillis();
            log.info("[PERF-DETAIL-RAW] enrichment: {}ms, 최종 {}건", t2 - t1, rows.size());

            // 페이지네이션
            int totalElements = rows.size();
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows.subList(fromIndex, toIndex));
            response.put("totalElements", totalElements);
        } catch (Exception e) {
            log.error("지급상세내역(raw) 조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    /** 업적년월(YYYYMM) → 지급월자(다음달 YYYYMM) */
    private String computePaymentMonth(String performanceMonth) {
        if (performanceMonth == null || performanceMonth.length() < 6) return performanceMonth;
        try {
            int y = Integer.parseInt(performanceMonth.substring(0, 4));
            int m = Integer.parseInt(performanceMonth.substring(4, 6));
            m++;
            if (m > 12) { m = 1; y++; }
            return String.format("%04d%02d", y, m);
        } catch (NumberFormatException e) {
            return performanceMonth;
        }
    }

    // ═══════════════════════════════════════════════════
    // 수수료건별리스트 (표준 + 수금조직)
    // SP: P_Pay_증권번호별수수료 / P_Pay_증권번호별수수료_표준_조직
    // ═══════════════════════════════════════════════════

    /**
     * 수수료건별리스트 조회 — SP 로직 일치:
     * 1. 구분 필터 3-way (정상/예외/시책제외)
     * 2. 수금조직 모드: 수금사원코드 기준 조직필터
     * 3. 예외/전체: Pay_수수료_예외처리2 UNION
     */
    public CommissionApiResponse<CommissionPaymentListRowResponse> searchCommissionList(
            String performanceMonth, String effectiveHq,
            String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode,
            String commissionName, String managementMode) {

        boolean isCollection = "collection".equals(managementMode);

        // SP 로직: 수수료 테이블의 조직코드 컬럼으로 직접 WHERE
        // 점포레벨에 따라 해당 컬럼만 eq, 하위 레벨은 필터 안 걸어서 전부 포함
        //   예: 씨제이2본부(레벨2) 선택 → 지사코드='0000000037' 만 걸고 지점/센터/팀은 전체
        String buCode = null;
        String orgStoreCode = null;
        String orgStoreLevel = null;
        if (effectiveHq != null && !effectiveHq.isBlank()) {
            var storeMap = closingDataCacheService.getStoreMap();
            var selectedStore = storeMap.get(effectiveHq);
            if (selectedStore != null) {
                orgStoreLevel = selectedStore.getStore(); // 점포레벨: "1","2","4","5","6"
            }
            // 사업단(레벨1) 탐색
            String current = effectiveHq;
            for (int depth = 0; depth < 10; depth++) {
                var info = storeMap.get(current);
                if (info == null) break;
                if ("1".equals(info.getStore())) { buCode = current; break; }
                current = info.getDirectStoreCode();
                if (current == null || current.isBlank()) break;
            }
            // 사업단보다 하위 조직 선택 시 → 해당 레벨 컬럼으로 직접 필터
            if (buCode != null && !buCode.equals(effectiveHq)) {
                orgStoreCode = effectiveHq;
            }
        }

        try {
            long t0 = System.currentTimeMillis();
            var q = payPolicyNumberCommission;

            // DB 조회 — 표준: 모집 조직코드, 수금조직: 수금 조직코드로 필터
            List<Tuple> tuples = transferFundSummaryRepository.searchTuples(
                    performanceMonth, buCode, orgStoreCode, orgStoreLevel,
                    null, insuranceTypeCode, insuranceCompanyCode,
                    policyNumber, employeeCode, commissionName, isCollection);

            // enrichment
            Map<String, String> insurerNameMap = closingDataCacheService.getInsurerNameMap();
            Set<String> missingProductKeys = new LinkedHashSet<>();
            for (var t : tuples) {
                String prodName = t.get(q.productName); String partner = t.get(q.partnerCompany); String pn = t.get(q.policyNumber);
                if ((prodName == null || prodName.isBlank()) && partner != null && pn != null) missingProductKeys.add(partner + "|" + pn);
            }
            Map<String, String> productNameMap = missingProductKeys.isEmpty() ? Map.of() : transferFundSummaryRepository.findProductNamesByPolicyKeys(missingProductKeys);

            var empMap = closingDataCacheService.getEmployeeMap();
            List<Map<String, Object>> rows = new ArrayList<>(tuples.size());
            for (var t : tuples) {
                rows.add(buildRow(t, q, empMap, insurerNameMap, productNameMap, isCollection));
            }

            // SP: 구분='예외' or '전체' → Pay_수수료_예외처리2 (예외처리구분='수입') UNION
            if ("예외".equals(commissionName) || "전체".equals(commissionName) || commissionName == null || commissionName.isBlank()) {
                List<Map<String, Object>> exceptionRows = findException2Rows(performanceMonth, buCode, employeeCode, insuranceCompanyCode, policyNumber, isCollection);
                rows.addAll(exceptionRows);
            }

            // SP GROUP BY 재현 (23키): 생보+손보비장기만, 손보장기는 raw
            rows = mergeBySpGroupBy(rows);

            log.info("[수수료건별리스트] {}ms, {}건", System.currentTimeMillis() - t0, rows.size());
            List<CommissionPaymentListRowResponse> content = rows.stream()
                    .map(CommissionPaymentListRowResponse::fromLegacyRow)
                    .toList();
            return CommissionApiResponse.success("조회 성공", content);
        } catch (Exception e) {
            log.error("[수수료건별리스트] error", e);
            return CommissionApiResponse.errorWithTotal(e.getMessage());
        }
    }

    private Map<String, Object> buildRow(Tuple t,
            com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPolicyNumberCommission q,
            Map<String, SyClosingEmployeeMaster> empMap,
            Map<String, String> insurerNameMap,
            Map<String, String> productNameMap,
            boolean isCollection) {
        Map<String, Object> m = new LinkedHashMap<>();
        String empCode = t.get(q.employeeCode);
        var emp = empMap.get(empCode);
        m.put("employeeCode", empCode);
        m.put("employeeName", emp != null ? emp.getEmployeeName() : empCode);
        m.put("headquartersName", emp != null ? emp.getBusinessUnitName() : "");
        m.put("branchName", emp != null ? emp.getHeadquartersName() : "");
        m.put("subBranchName", emp != null ? emp.getSubBranchName() : "");
        m.put("centerName", emp != null ? emp.getName() : "");
        m.put("teamName", emp != null ? emp.getTeamName() : "");
        m.put("policyNumber", t.get(q.policyNumber));
        m.put("productInsuranceType", t.get(q.productType));
        String productName = t.get(q.productName); String pc = t.get(q.partnerCompany); String pn = t.get(q.policyNumber);
        if ((productName == null || productName.isBlank()) && pc != null && pn != null) productName = productNameMap.get(pc + "|" + pn);
        m.put("productName", productName != null ? productName : "");
        m.put("contractDate", t.get(q.contractDate));
        m.put("partnerCompanyName", pc != null ? insurerNameMap.getOrDefault(pc, pc) : "");
        m.put("contractor", t.get(q.contractorName)); m.put("paymentMethod", t.get(q.paymentMethod));
        m.put("installment", t.get(q.paymentInstallment)); m.put("productCategory", t.get(q.category));
        m.put("vehicleNumber", t.get(q.vehicleNumber)); m.put("detailType", t.get(q.detailType));
        m.put("lastPaymentDate", t.get(q.lastPaymentDate)); m.put("contractStatus", t.get(q.status));
        m.put("paidPremium", t.get(q.premium)); m.put("convertedPremium", t.get(q.convertedPremium));
        m.put("oaConversion", t.get(q.oaConversion));
        m.put("recruitCommission", t.get(q.firstCommission)); m.put("oaCommission", 0L);
        m.put("maintenanceCommission", t.get(q.maintenanceCommission));
        m.put("refundCommission", t.get(q.refundCommission)); m.put("otherCommission", t.get(q.otherCommission));
        long total = toLong(t.get(q.firstCommission)) + toLong(t.get(q.maintenanceCommission)) + toLong(t.get(q.refundCommission)) + toLong(t.get(q.otherCommission));
        m.put("totalCommission", total); m.put("totalExcludeOA", total);
        m.put("collectionCommission", t.get(q.collectionCommission));
        m.put("autoProportional", t.get(q.autoProportionalCommission)); m.put("autoPerformance", t.get(q.autoPerformanceCommission));
        m.put("partnerType", pc != null && pc.startsWith("ISR1") ? "생보" : pc != null && pc.startsWith("ISR2") ? "손보" : "");
        m.put("insuranceType", t.get(q.insuranceType));
        if (isCollection) {
            String collEmpCode = t.get(q.collectionEmployeeCode); var collEmp = empMap.get(collEmpCode);
            m.put("collectionEmployeeCode", collEmpCode);
            m.put("collectionEmployeeName", collEmp != null ? collEmp.getEmployeeName() : collEmpCode != null ? collEmpCode : "");
            m.put("collectionHeadquartersName", collEmp != null ? collEmp.getBusinessUnitName() : "");
            m.put("collectionBranchName", collEmp != null ? collEmp.getHeadquartersName() : "");
            m.put("collectionSubBranchName", collEmp != null ? collEmp.getSubBranchName() : "");
            m.put("collectionCenterName", collEmp != null ? collEmp.getName() : "");
            m.put("collectionTeamName", collEmp != null ? collEmp.getTeamName() : "");
        }
        return m;
    }

    /**
     * Pay_수수료_예외처리2에서 예외처리구분='수입' 건 조회 — SP UNION 로직
     */
    private List<Map<String, Object>> findException2Rows(
            String performanceMonth, String buCode, String employeeCode,
            String insuranceCompanyCode, String policyNumber, boolean isCollection) {
        String sql = "SELECT 수금사원, 지급_공제항목, 지급액, 공제액, 증권번호, 보험사코드, 보험사명, 본부코드 " +
                "FROM Pay_수수료_예외처리2 WITH(NOLOCK) " +
                "WHERE 업적년월 = ? AND 예외처리구분 = '수입'";
        List<Object> params = new ArrayList<>();
        params.add(performanceMonth);
        if (buCode != null && !buCode.isBlank()) { sql += " AND 본부코드 = ?"; params.add(buCode); }
        if (employeeCode != null && !employeeCode.isBlank()) { sql += " AND 수금사원 LIKE ?"; params.add(employeeCode + "%"); }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank()) { sql += " AND 보험사코드 = ?"; params.add(insuranceCompanyCode); }
        if (policyNumber != null && !policyNumber.isBlank()) { sql += " AND 증권번호 = ?"; params.add(policyNumber); }

        var empMap = closingDataCacheService.getEmployeeMap();
        List<Map<String, Object>> rows = new ArrayList<>();
        jdbcTemplate.query(sql, params.toArray(), rs -> {
            Map<String, Object> m = new LinkedHashMap<>();
            String empCode = rs.getString("수금사원");
            var emp = empMap.get(empCode);
            m.put("employeeCode", empCode);
            m.put("employeeName", emp != null ? emp.getEmployeeName() : empCode);
            m.put("headquartersName", emp != null ? emp.getBusinessUnitName() : "");
            m.put("branchName", emp != null ? emp.getHeadquartersName() : "");
            m.put("subBranchName", emp != null ? emp.getSubBranchName() : "");
            m.put("centerName", emp != null ? emp.getName() : "");
            m.put("teamName", emp != null ? emp.getTeamName() : "");
            m.put("policyNumber", rs.getString("증권번호"));
            m.put("productCategory", "예외");
            m.put("detailType", rs.getString("지급_공제항목"));
            m.put("partnerCompanyName", rs.getString("보험사명"));
            m.put("recruitCommission", rs.getLong("지급액"));
            m.put("refundCommission", rs.getLong("공제액"));
            long total = rs.getLong("지급액") + rs.getLong("공제액");
            m.put("totalCommission", total); m.put("totalExcludeOA", total);
            m.put("partnerType", "");
            if (isCollection) {
                m.put("collectionEmployeeCode", empCode);
                m.put("collectionEmployeeName", emp != null ? emp.getEmployeeName() : "");
                m.put("collectionHeadquartersName", emp != null ? emp.getBusinessUnitName() : "");
                m.put("collectionBranchName", emp != null ? emp.getHeadquartersName() : "");
                m.put("collectionSubBranchName", emp != null ? emp.getSubBranchName() : "");
                m.put("collectionCenterName", emp != null ? emp.getName() : "");
                m.put("collectionTeamName", emp != null ? emp.getTeamName() : "");
            }
            rows.add(m);
        });
        return rows;
    }

    /**
     * SP GROUP BY 재현:
     * - 생보 + 손보(비장기): 동일 키(사원+증번+상세구분+납입회차+상태+보험료)로 합산 (수수료=SUM, 보험료=MAX)
     * - 손보(장기): raw rows 그대로 (SP "2. 손보[장기] : 원장 그대로 저장")
     */
    /**
     * SP P_Pay_증권번호별수수료 GROUP BY 정확 재현.
     * - 생보 + 손보(비장기): 23개 키로 GROUP BY, 수수료=SUM, 보험료=MAX
     * - 손보(장기): raw rows 그대로
     *
     * SP GROUP BY 키 (L129-130):
     * 수령사원코드, 수령사원명, 본부명, 지사명, 지점명, 센터명, 팀명,
     * 증권번호, 상품구분, 상품명, 계약일자, 제휴사명, 계약자명, 납입방법, 납입회차,
     * 최종납입일, 구분, 상세구분, 상태, 차량번호, 환산보험료, 제휴사구분, 보종
     */
    private List<Map<String, Object>> mergeBySpGroupBy(List<Map<String, Object>> rows) {
        List<Map<String, Object>> result = new ArrayList<>();
        Map<String, Map<String, Object>> mergeMap = new LinkedHashMap<>();
        String[] sumKeys = {"recruitCommission", "oaCommission", "maintenanceCommission", "refundCommission",
                "otherCommission", "totalCommission", "totalExcludeOA", "collectionCommission",
                "autoProportional", "autoPerformance"};
        String[] maxKeys = {"paidPremium", "convertedPremium", "oaConversion"};

        for (Map<String, Object> row : rows) {
            String partnerType = str(row, "partnerType");
            String prod = str(row, "productInsuranceType");

            // SP: 손보(장기) → raw 그대로
            if ("손보".equals(partnerType) && "장기".equals(prod)) {
                result.add(row);
                continue;
            }

            // SP GROUP BY 23개 키 재현
            // 사원명/조직명은 enrichment 결과라 동일 사원이면 같으므로 생략 가능
            String key = str(row, "employeeCode")           // 수령사원코드
                    + "\t" + str(row, "employeeName")        // 수령사원명
                    + "\t" + str(row, "headquartersName")    // 본부명(=사업단명)
                    + "\t" + str(row, "branchName")          // 지사명(=본부명)
                    + "\t" + str(row, "subBranchName")       // 지점명
                    + "\t" + str(row, "centerName")          // 센터명
                    + "\t" + str(row, "teamName")            // 팀명
                    + "\t" + str(row, "policyNumber")        // 증권번호
                    + "\t" + str(row, "productInsuranceType")// 상품구분
                    + "\t" + str(row, "productName")         // 상품명
                    + "\t" + str(row, "contractDate")        // 계약일자
                    + "\t" + str(row, "partnerCompanyName")  // 제휴사명
                    + "\t" + str(row, "contractor")          // 계약자명
                    + "\t" + str(row, "paymentMethod")       // 납입방법
                    + "\t" + str(row, "installment")         // 납입회차
                    + "\t" + str(row, "lastPaymentDate")     // 최종납입일
                    + "\t" + str(row, "productCategory")     // 구분
                    + "\t" + str(row, "detailType")          // 상세구분
                    + "\t" + str(row, "contractStatus")      // 상태
                    + "\t" + str(row, "vehicleNumber")       // 차량번호
                    + "\t" + toLong(row.get("convertedPremium")) // 환산보험료
                    + "\t" + str(row, "partnerType")         // 제휴사구분
                    + "\t" + str(row, "insuranceType");      // 보종

            if (mergeMap.containsKey(key)) {
                Map<String, Object> existing = mergeMap.get(key);
                for (String k : sumKeys) {
                    existing.put(k, toLong(existing.get(k)) + toLong(row.get(k)));
                }
                for (String k : maxKeys) {
                    long ev = toLong(existing.get(k));
                    long rv = toLong(row.get(k));
                    if (rv > ev) existing.put(k, rv);
                }
            } else {
                mergeMap.put(key, new LinkedHashMap<>(row));
            }
        }
        result.addAll(mergeMap.values());
        return result;
    }

    private static long toLong(Object v) {
        if (v == null) return 0L;
        if (v instanceof Number) return ((Number) v).longValue();
        try { return Long.parseLong(v.toString()); } catch (Exception e) { return 0L; }
    }

    private String str(Map<String, Object> m, String key) {
        Object v = m.get(key);
        return v != null ? v.toString() : "";
    }
}
