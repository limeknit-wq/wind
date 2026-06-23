package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;

import com.querydsl.core.Tuple;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaster.contractMaster;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractSGMaster.contractSGMaster;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

/**
 * 수금마스터(계약_수금마스터) QueryDSL Repository
 * — 조직필터: SY_마감_사원마스터 서브쿼리 방식 (점포코드 수십개 → DB 서브쿼리 1회)
 */
@Slf4j
@Repository
public class ContractSGMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractSGMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    // ── Search Methods ──

    /**
     * SP P_CollectionList_수금리스트 재현 — 수금마스터 INNER JOIN 계약마스터 (DB 1회)
     * enrichment 불필요: 상품명, 피보험자명, 모집사원코드 등을 JOIN으로 직접 가져옴
     */
    public List<Tuple> search(
            String dateFrom, String dateTo,
            String insuranceCompanyCode, String policyNumber,
            String contractStatus, String contractorName, String insuredName,
            String insuranceTypeCode,
            String recruitEmployeeCode, String collectionEmployeeCode,
            Collection<String> orgStoreCodes, String latestMonth,
            String lastPaymentMonth, String managementMode) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(checkDateRange(dateFrom, dateTo))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkContractStatus(contractStatus))
                .and(checkContractorName(contractorName))
                .and(checkInsuranceType(insuranceTypeCode))
                .and(checkRecruitEmployeeCode(recruitEmployeeCode))
                .and(checkCollectionEmployeeCode(collectionEmployeeCode))
                .and(checkLastPaymentMonth(lastPaymentMonth));

        // 피보험자명 필터 — SP: G.주피보험자명 LIKE @피보험자명
        if (insuredName != null && !insuredName.isBlank()) {
            base.and(contractMaster.insuredName.contains(insuredName));
        }

        // 조직필터: SP의 F_ORG_TopDown → 수금/모집 직상점포 기준
        if (orgStoreCodes != null && !orgStoreCodes.isEmpty()) {
            var empCodePath = "O".equals(managementMode)
                    ? contractSGMaster.colUnnamed3
                    : contractSGMaster.colUnnamed4;
            base.and(empCodePath.in(
                    JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                            .from(syClosingEmployeeMaster)
                            .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                    .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes)))
            ));
        }

        List<Tuple> result = queryFactory
                .select(
                        // 수금마스터 컬럼
                        contractSGMaster.colUnnamed,           // 0: 최종월도
                        contractSGMaster.paymentInstallment,   // 1: 납입회차
                        contractSGMaster.insuranceCompanyCode, // 2: 보험사코드
                        contractSGMaster.policyNumber,         // 3: 증권번호
                        contractSGMaster.contractorName,       // 4: 계약자명(수금)
                        contractSGMaster.premium,              // 5: 보험료
                        contractSGMaster.depositPremium,       // 6: 입금보험료
                        contractSGMaster.colUnnamed2,          // 7: 최종입금일
                        contractSGMaster.contractDate,         // 8: 계약일자(수금)
                        contractSGMaster.contractStatus,       // 9: 계약상태(수금)
                        contractSGMaster.Status,               // 10: 수금상태
                        contractSGMaster.collectionMethod,     // 11: 수금방법
                        contractSGMaster.transferDate,         // 12: 이체일자
                        contractSGMaster.colUnnamed4,          // 13: 수금인사번
                        contractSGMaster.EmployeeName2,        // 14: 수금사원명(수금)
                        contractSGMaster.Agent2,               // 15: 수금사용인코드
                        contractSGMaster.colUnnamed3,          // 16: 모집인사번
                        contractSGMaster.EmployeeName,         // 17: 모집사원명(수금)
                        contractSGMaster.DateValue,            // 18: 수금반영일자
                        contractSGMaster.modifyDate,           // 19: 수정일자
                        // 계약마스터 JOIN 컬럼
                        contractMaster.insuredName,            // 20: 피보험자명
                        contractMaster.productName,            // 21: 상품명
                        contractMaster.contractorName,         // 22: 계약자명(계약)
                        contractMaster.contractDate,           // 23: 계약일자(계약)
                        contractMaster.contractStatus,         // 24: 계약상태(계약)
                        contractMaster.recruitEmployeeCode,    // 25: 모집사원코드(계약)
                        contractMaster.collectionEmployeeCode, // 26: 수금사원코드(계약)
                        contractMaster.paymentCycle,           // 27: 납입주기(계약)
                        contractMaster.transferDate             // 28: 이체일(계약)
                )
                .from(contractSGMaster)
                .innerJoin(contractMaster)
                    .on(contractSGMaster.insuranceCompanyCode.eq(contractMaster.insuranceCompanyCode)
                        .and(contractSGMaster.policyNumber.eq(contractMaster.policyNumber)))
                .where(base)
                .fetch();

        log.info("[PERF-SG-QDsl] searchWithJoin: {}ms, 점포{}개, {}건",
                System.currentTimeMillis() - t0,
                orgStoreCodes != null ? orgStoreCodes.size() : 0,
                result.size());
        return result;
    }

    /**
     * 보험사코드+증권번호로 수금마스터 조회 — null 파라미터는 조건에서 제외
     */
    public List<ContractSGMaster> search(
            String insuranceCompanyCode, String policyNumber) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber));
        return queryFactory.selectFrom(contractSGMaster)
                .where(conditions).fetch();
    }

    /**
     * 수금마스터 페이지네이션 조회 (다중 필터)
     */
    public Page<ContractSGMaster> searchPaged(
            String insuranceCompanyCode, String policyNumber,
            String contractorName, String contractStatus,
            String dateFrom, String dateTo,
            Pageable pageable) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkContractorName(contractorName))
                .and(checkContractStatus(contractStatus))
                .and(checkDateRange(dateFrom, dateTo));

        long total = queryFactory.select(contractSGMaster.count())
                .from(contractSGMaster).where(conditions).fetchOne();

        List<ContractSGMaster> content = queryFactory.selectFrom(contractSGMaster)
                .where(conditions)
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    // ── BooleanExpression (private, null -> skip) ──

    /** 수금반영일자(DateValue) BETWEEN — "-" 제거 후 비교 */
    private BooleanExpression checkDateRange(String dateFrom, String dateTo) {
        String normFrom = dateFrom != null ? dateFrom.replace("-", "") : null;
        String normTo = dateTo != null ? dateTo.replace("-", "") : null;
        boolean hasFrom = normFrom != null && !normFrom.isBlank();
        boolean hasTo = normTo != null && !normTo.isBlank();

        if (hasFrom && hasTo) {
            return contractSGMaster.DateValue.between(normFrom, normTo);
        } else if (hasFrom) {
            return contractSGMaster.DateValue.goe(normFrom);
        } else if (hasTo) {
            return contractSGMaster.DateValue.loe(normTo);
        }
        return null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank())
                ? contractSGMaster.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    private BooleanExpression checkPolicyNumber(String policyNumber) {
        return (policyNumber != null && !policyNumber.isBlank())
                ? contractSGMaster.policyNumber.eq(policyNumber) : null;
    }

    private BooleanExpression checkContractStatus(String contractStatus) {
        return (contractStatus != null && !contractStatus.isBlank())
                ? contractSGMaster.contractStatus.eq(contractStatus) : null;
    }

    private BooleanExpression checkContractorName(String contractorName) {
        return (contractorName != null && !contractorName.isBlank())
                ? contractSGMaster.contractorName.contains(contractorName) : null;
    }

    /** 생손보구분: "S"(생보)→ISR1%, "L"(손보)→ISR2% */
    private BooleanExpression checkInsuranceType(String insuranceTypeCode) {
        if (insuranceTypeCode == null || insuranceTypeCode.isBlank()) return null;
        if ("S".equals(insuranceTypeCode) || "life".equals(insuranceTypeCode)) {
            return contractSGMaster.insuranceCompanyCode.like("ISR1%");
        } else if ("L".equals(insuranceTypeCode) || "nonlife".equals(insuranceTypeCode)) {
            return contractSGMaster.insuranceCompanyCode.like("ISR2%");
        }
        return null;
    }

    /** 최종월도(colUnnamed) 필터 — YYYYMM 형식으로 startsWith 비교 */
    private BooleanExpression checkLastPaymentMonth(String lastPaymentMonth) {
        if (lastPaymentMonth == null || lastPaymentMonth.isBlank()) return null;
        String norm = lastPaymentMonth.replace("-", "");
        if (norm.length() >= 6) {
            return contractSGMaster.colUnnamed.startsWith(norm.substring(0, 6));
        }
        return null;
    }

    private BooleanExpression checkRecruitEmployeeCode(String recruitEmployeeCode) {
        return (recruitEmployeeCode != null && !recruitEmployeeCode.isBlank())
                ? contractSGMaster.colUnnamed3.eq(recruitEmployeeCode) : null;
    }

    private BooleanExpression checkCollectionEmployeeCode(String collectionEmployeeCode) {
        return (collectionEmployeeCode != null && !collectionEmployeeCode.isBlank())
                ? contractSGMaster.colUnnamed4.eq(collectionEmployeeCode) : null;
    }
}
