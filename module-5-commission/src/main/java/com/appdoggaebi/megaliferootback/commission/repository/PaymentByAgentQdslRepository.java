package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto1_PaymentByAgent;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPaymentBusinessDContractUpload.paymentBusinessDContractUpload;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionDetailEmployee.commissionDetailEmployee;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionDetailEmployeeMegaRich.commissionDetailEmployeeMegaRich;
import static com.appdoggaebi.megaliferootback.common.domain.entity.QEmployeeMasterV.employeeMasterV;

/**
 * 지급수수료설계사별현황 — SP P_지급_수수료현황_사원 을 QueryDSL 로 구현.
 * <p>
 * SP 로직:
 * 1. 메인: 지급_사업단계약업로드(본부코드=@사업단코드 AND 업적년월=@업적년월
 *    AND (초회수수료<>0 OR 유지수수료<>0 OR 환수수수료<>0))
 *    INNER JOIN 사원마스터V (사원코드) — 조직 LIKE 필터(사업단/본부/지점/센터/팀/사원코드)
 *    + 사원명/본부명/지점명/센터명/팀명 enrichment.
 * 2. 수수료 피벗: 수수료상세_사원 (@사업단코드='0000000003' → _메가리치)
 *    JOIN on 보험사코드=제휴사 AND 증권번호 AND SEQNO=정산월초, 수수료명별 피벗
 *    ('초회수수료','유지수수료','환수수수료','팀장수수료','지점장수수료','본부장수수료').
 *    지급수수료 = 초회+유지+환수.
 * 3. 직책 마스킹(@조회등급): FC→팀장/지점장/본부장=0; 팀장→지점장/본부장=0; 지점장→본부장=0.
 * 4. 보험사명: SY_HRCODE IS01 (insurerNameMap 으로 enrichment — 서비스에서 처리).
 * 5. 정렬: 센터명.
 * <p>
 * 조직필터/보험사명을 제외한 모든 조건은 DB WHERE 에서 처리한다.
 * 수수료 피벗은 본부코드+업적년월 단위 1회 조회(소형 결과) → 메모리 Map 으로 매칭
 * (MSSQL IN 2100 제한 회피, SP 와 동일한 #tmp지급수수료 전체 적재 방식).
 */
@Slf4j
@Repository
public class PaymentByAgentQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PaymentByAgentQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    private static final String MEGARICH_CODE = "0000000003";

    public List<Dto1_PaymentByAgent> search(
            String performanceMonth, String businessUnitCode,
            String headquartersCode, String subBranchCode,
            String centerCode, String teamCode,
            String employeeCode, String inquiryGrade) {

        long t0 = System.currentTimeMillis();

        // ── 1. 메인 조회 (upload INNER JOIN 사원마스터V) ──
        var u = paymentBusinessDContractUpload;
        var e = employeeMasterV;

        BooleanBuilder where = new BooleanBuilder()
                // SP: 본부코드 = @사업단코드 (업로드 테이블의 본부코드 컬럼 = 사업단코드 의미)
                .and(u.headquartersCode.eq(businessUnitCode))
                .and(u.performanceMonth.eq(performanceMonth))
                // SP: 초회<>0 OR 유지<>0 OR 환수<>0
                .and(u.firstCommission.ne(0L)
                        .or(u.maintenanceCommission.ne(0L))
                        .or(u.refundCommission.ne(0L)));

        // SP: 사원마스터V 조직 LIKE 필터 (사업단/본부/지점/센터/팀/사원코드 like @x+'%')
        where.and(likeStart(e.businessUnit, businessUnitCode));
        where.and(likeStart(e.headquarters, headquartersCode));
        where.and(likeStart(e.subBranch, subBranchCode));
        where.and(likeStart(e.center, centerCode));
        where.and(likeStart(e.team, teamCode));
        where.and(likeStart(e.employeeCode, employeeCode));

        List<Tuple> mainRows = queryFactory
                .select(u.policyNumber, u.contractDate, u.insuranceCompanyCode, u.employeeCode,
                        u.productCategory, u.insuranceType, u.paymentMethod, u.productName, u.premium,
                        u.vehicleNumber, u.contractor, u.insured,
                        u.convertedPremium, u.paymentInstallment, u.Category, u.DateValue,
                        u.Amount, u.seqno,
                        e.employeeName, e.headquartersName, e.subBranchName, e.centerName, e.teamName)
                .from(u)
                .innerJoin(e).on(u.employeeCode.eq(e.employeeCode))
                .where(where)
                .orderBy(e.centerName.asc())
                .fetch();

        long t1 = System.currentTimeMillis();

        // ── 2. 수수료 피벗 Map 구성 (본부코드+업적년월 전체 1회 조회) ──
        // key: 제휴사 | 증권번호 | 정산월초(=upload.SEQNO)
        Map<String, long[]> commMap = loadCommissionPivot(businessUnitCode, performanceMonth);

        long t2 = System.currentTimeMillis();

        // ── 3. 결과 조립 + 직책 마스킹 ──
        boolean maskTeam = "FC".equals(inquiryGrade);
        boolean maskBranch = "FC".equals(inquiryGrade) || "팀장".equals(inquiryGrade);
        boolean maskHq = "FC".equals(inquiryGrade) || "팀장".equals(inquiryGrade) || "지점장".equals(inquiryGrade);

        List<Dto1_PaymentByAgent> result = new ArrayList<>(mainRows.size());
        for (Tuple t : mainRows) {
            Dto1_PaymentByAgent dto = new Dto1_PaymentByAgent();
            String policyNumber = t.get(u.policyNumber);
            String insuranceCompanyCode = t.get(u.insuranceCompanyCode);
            Long seqno = t.get(u.seqno);

            dto.setEmployeeCode(t.get(u.employeeCode));
            dto.setEmployeeName(t.get(e.employeeName));
            dto.setContractDate(t.get(u.contractDate));
            // 보험사명은 서비스에서 insurerNameMap 으로 채움 — 우선 코드 보관
            dto.setInsuranceCompanyName(insuranceCompanyCode);
            dto.setPolicyNumber(policyNumber);
            dto.setProductInsuranceType(t.get(u.productCategory)); // SP: 상품종류
            dto.setProductCategory(t.get(u.insuranceType));        // SP: 보종
            dto.setPaymentMethod(t.get(u.paymentMethod));
            dto.setProductName(t.get(u.productName));
            dto.setVehicleNumber(t.get(u.vehicleNumber));
            dto.setContractor(t.get(u.contractor));
            dto.setInsured(t.get(u.insured));
            dto.setPaidPremium(t.get(u.premium));
            dto.setConvertedPremium(t.get(u.convertedPremium));
            dto.setInstallment(t.get(u.paymentInstallment));
            dto.setPaymentType(t.get(u.Category)); // SP: 납입구분
            dto.setReceiptDate(t.get(u.DateValue));
            Long amt = t.get(u.Amount);
            dto.setIncentiveAmount(amt != null ? amt : 0L);
            dto.setHeadquartersName(t.get(e.headquartersName));
            dto.setSubBranchName(t.get(e.subBranchName));
            dto.setCenterName(t.get(e.centerName));
            dto.setTeamName(t.get(e.teamName));

            // 수수료 피벗 매칭: 보험사코드=제휴사 AND 증권번호 AND SEQNO=정산월초
            long first = 0, maint = 0, refund = 0, team = 0, branch = 0, hq = 0;
            String key = key(insuranceCompanyCode, policyNumber, seqno);
            long[] c = key != null ? commMap.get(key) : null;
            if (c != null) {
                first = c[0]; maint = c[1]; refund = c[2];
                team = c[3]; branch = c[4]; hq = c[5];
            }
            dto.setPaidCommission(first + maint + refund); // 지급수수료 = 초회+유지+환수
            dto.setTeamLeaderCommission(maskTeam ? 0L : team);
            dto.setBranchLeaderCommission(maskBranch ? 0L : branch);
            dto.setHeadquartersLeaderCommission(maskHq ? 0L : hq);

            result.add(dto);
        }

        log.info("[지급수수료설계사별] main={}ms({}건), comm={}ms({}키), 조립후 {}건",
                t1 - t0, mainRows.size(), t2 - t1, commMap.size(), result.size());
        return result;
    }

    /**
     * 수수료상세_사원(또는 _메가리치)에서 본부코드+업적년월 전체를 1회 조회하여
     * key(제휴사|증권번호|정산월초) → [초회,유지,환수,팀장,지점장,본부장] 누적 Map 구성.
     * SP 의 #tmp지급수수료 전체 적재 + 수수료명별 UPDATE 와 동일.
     */
    private Map<String, long[]> loadCommissionPivot(String businessUnitCode, String performanceMonth) {
        Map<String, long[]> map = new HashMap<>();

        List<Tuple> rows;
        if (MEGARICH_CODE.equals(businessUnitCode)) {
            var m = commissionDetailEmployeeMegaRich;
            rows = queryFactory
                    .select(m.partnerCompany, m.policyNumber, m.settlementMonthPremium,
                            m.commissionName, m.paymentAmount)
                    .from(m)
                    .where(m.headquartersCode.eq(businessUnitCode)
                            .and(m.performanceMonth.eq(performanceMonth)))
                    .fetch();
            for (Tuple t : rows) {
                accumulate(map, t.get(m.partnerCompany), t.get(m.policyNumber),
                        t.get(m.settlementMonthPremium), t.get(m.commissionName), t.get(m.paymentAmount));
            }
        } else {
            var m = commissionDetailEmployee;
            rows = queryFactory
                    .select(m.partnerCompany, m.policyNumber, m.settlementMonthPremium,
                            m.commissionName, m.paymentAmount)
                    .from(m)
                    .where(m.headquartersCode.eq(businessUnitCode)
                            .and(m.performanceMonth.eq(performanceMonth)))
                    .fetch();
            for (Tuple t : rows) {
                accumulate(map, t.get(m.partnerCompany), t.get(m.policyNumber),
                        t.get(m.settlementMonthPremium), t.get(m.commissionName), t.get(m.paymentAmount));
            }
        }
        return map;
    }

    private void accumulate(Map<String, long[]> map, String partner, String policy,
                            Long settlementMonth, String commName, Long amount) {
        String key = key(partner, policy, settlementMonth);
        if (key == null || commName == null) return;
        int idx;
        switch (commName) {
            case "초회수수료": idx = 0; break;
            case "유지수수료": idx = 1; break;
            case "환수수수료": idx = 2; break;
            case "팀장수수료": idx = 3; break;
            case "지점장수수료": idx = 4; break;
            case "본부장수수료": idx = 5; break;
            default: return;
        }
        long[] arr = map.computeIfAbsent(key, k -> new long[6]);
        arr[idx] += (amount != null ? amount : 0L);
    }

    /** SP JOIN key: 제휴사 + 증권번호 + 정산월초(=upload.SEQNO). 정산월초가 null 이면 매칭 불가. */
    private String key(String partner, String policy, Long settlementMonthOrSeqno) {
        if (settlementMonthOrSeqno == null) return null;
        return (partner == null ? "" : partner) + "|" + (policy == null ? "" : policy)
                + "|" + settlementMonthOrSeqno;
    }

    /** like @x + '%'. 빈 값/null 이면 조건 없음 (SP 기본값 '' → like '%' = 전체). */
    private BooleanExpression likeStart(com.querydsl.core.types.dsl.StringPath path, String value) {
        if (value == null || value.isBlank()) return null;
        return path.startsWith(value);
    }
}
