package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.List;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterGa.contractMasterGa;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

/**
 * 계약마스터_GA QueryDSL Repository
 * — 조직필터: SY_마감_사원마스터 서브쿼리 방식 (점포코드 수십개 → DB 서브쿼리 1회)
 */
@Slf4j
@Repository
public class ContractMasterGaQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public ContractMasterGaQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 계약현황 전체 조회 — null 파라미터는 조건에서 제외
     * 조직필터: orgStoreCodes(BFS 하위 점포코드) + latestMonth → DB 서브쿼리 1회
     */
    public List<ContractMasterGa> search(
            String partnerCompany, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractor, String insured,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productCategory,
            String paymentMethod, String managementMode,
            Collection<String> orgStoreCodes, String latestMonth, boolean simpleRegistrationOnly,
            String productName, String productCode, String contractorPhone, String birthDate,
            String recruitEmployeeName, String collectionEmployeeName) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(checkPartnerCompany(partnerCompany))
                .and(checkPolicyNumber(policyNumber))
                .and(checkContractStatus(contractStatus))
                .and(checkProductCategory(productCategory))
                .and(checkPaymentMethod(paymentMethod))
                .and(checkRecruitEmployeeCode(recruitEmployeeCode))
                .and(checkCollectionEmployeeCode(collectionEmployeeCode))
                .and(checkContractDateRange(contractDateFrom, contractDateTo))
                .and(checkContractType(contractType))
                .and(checkInsuranceTypeCode(insuranceTypeCode))
                .and(checkContractor(contractor))
                .and(checkInsured(insured))
                .and(checkProductName(productName))
                .and(checkProductCode(productCode))
                .and(checkContractorPhone(contractorPhone))
                .and(checkBirthDate(birthDate));

        // 사원명 검색: SY_마감_사원마스터 서브쿼리로 사원코드 역조회
        if (recruitEmployeeName != null && !recruitEmployeeName.isBlank()) {
            base.and(contractMasterGa.recruitEmployeeCode.in(
                    JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                            .from(syClosingEmployeeMaster)
                            .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                    .and(syClosingEmployeeMaster.employeeName.contains(recruitEmployeeName)))));
        }
        if (collectionEmployeeName != null && !collectionEmployeeName.isBlank()) {
            base.and(contractMasterGa.collectionEmployeeCode.in(
                    JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                            .from(syClosingEmployeeMaster)
                            .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                    .and(syClosingEmployeeMaster.employeeName.contains(collectionEmployeeName)))));
        }

        if (simpleRegistrationOnly) {
            base.and(contractMasterGa.RegisterDate.isNotNull()
                    .and(contractMasterGa.RegisterDate.ne("")));
        }

        // 조직 필터: 서브쿼리 방식
        if (orgStoreCodes != null && !orgStoreCodes.isEmpty()) {
            var subquery = JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                    .from(syClosingEmployeeMaster)
                    .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                            .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes)));

            if ("2".equals(managementMode)) {
                base.and(contractMasterGa.recruitEmployeeCode.in(subquery));
            } else if ("1".equals(managementMode)) {
                base.and(contractMasterGa.collectionEmployeeCode.in(subquery));
            } else {
                base.and(contractMasterGa.collectionEmployeeCode.in(subquery)
                        .or(contractMasterGa.recruitEmployeeCode.in(subquery)));
            }
        }

        List<ContractMasterGa> result = queryFactory
                .selectFrom(contractMasterGa).where(base).fetch();
        log.info("[PERF-GA-QDsl] search(서브쿼리): {}ms, 점포{}개, {}건, mode={}",
                System.currentTimeMillis() - t0,
                orgStoreCodes != null ? orgStoreCodes.size() : 0,
                result.size(), managementMode);
        return result;
    }

    @Transactional
    public ContractMasterGa save(ContractMasterGa entity) {
        return em.merge(entity);
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkPartnerCompany(String val) {
        if (val == null || val.isBlank()) return null;
        // 생보/손보 prefix (ISR1, ISR2) → startsWith, 개별 코드 (ISR101 등) → eq
        if (val.length() <= 4) return contractMasterGa.partnerCompany.startsWith(val);
        return contractMasterGa.partnerCompany.eq(val);
    }

    private BooleanExpression checkPolicyNumber(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.policyNumber.eq(val) : null;
    }

    private BooleanExpression checkContractStatus(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.contractStatus.eq(val) : null;
    }

    private BooleanExpression checkContractType(String val) {
        if (val == null || val.isBlank()) return null;
        // SP: 장기 조회 시 계약구분=NULL/빈값도 장기로 포함 (DELETE WHERE 계약구분 IN ('자동차','일반'))
        // 일반 조회 시에는 정확히 '일반'만 매칭
        if ("장기".equals(val)) {
            return contractMasterGa.contractType.eq(val)
                    .or(contractMasterGa.contractType.isNull())
                    .or(contractMasterGa.contractType.eq(""));
        }
        return contractMasterGa.contractType.eq(val);
    }

    /** 생손보구분: "life"->'생%', "nonlife"->'손%' (보종코드 = 생CI, 생변저, 손연 등) */
    private BooleanExpression checkInsuranceTypeCode(String val) {
        if (val == null || val.isBlank()) return null;
        if ("life".equals(val)) return contractMasterGa.insuranceTypeCode.startsWith("생");
        if ("nonlife".equals(val)) return contractMasterGa.insuranceTypeCode.startsWith("손");
        return null;
    }

    private BooleanExpression checkContractor(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.contractor.contains(val) : null;
    }

    private BooleanExpression checkInsured(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.insured.contains(val) : null;
    }

    private BooleanExpression checkRecruitEmployeeCode(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.recruitEmployeeCode.eq(val) : null;
    }

    private BooleanExpression checkCollectionEmployeeCode(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.collectionEmployeeCode.eq(val) : null;
    }

    private BooleanExpression checkProductCategory(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.productCategory.eq(val) : null;
    }

    private BooleanExpression checkPaymentMethod(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.paymentMethod.eq(val) : null;
    }

    private BooleanExpression checkProductName(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.productName.contains(val) : null;
    }

    private BooleanExpression checkProductCode(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.productCode.eq(val) : null;
    }

    private BooleanExpression checkContractorPhone(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.contractorMobile.contains(val) : null;
    }

    private BooleanExpression checkBirthDate(String val) {
        // 계약자주민번호 앞 6자리 = 생년월일 (YYMMDD)
        return (val != null && !val.isBlank()) ? contractMasterGa.contractorResidentNumber.startsWith(val.replace("-", "")) : null;
    }

    private BooleanExpression checkContractDateRange(String from, String to) {
        String f = (from != null && !from.isBlank()) ? from.replace("-", "") : null;
        String t = (to != null && !to.isBlank()) ? to.replace("-", "") : null;

        if (f != null && t != null) {
            return contractMasterGa.contractDate.goe(f).and(contractMasterGa.contractDate.loe(t));
        }
        if (f != null) return contractMasterGa.contractDate.goe(f);
        if (t != null) return contractMasterGa.contractDate.loe(t);
        return null;
    }
}
