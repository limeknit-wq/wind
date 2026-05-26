package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionContractUpload;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionContractUpload.commissionContractUpload;

/**
 * 수수료계약업로드 QueryDSL Repository
 * SP: P_수수료계약업로드_수입_조회
 */
@Slf4j
@Repository
public class CommissionContractUploadQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionContractUploadQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CommissionContractUpload> search(
            String applyMonth, String headquartersCode,
            String employeeCode, String insuranceCompanyCode,
            String policyNumber, String insuranceType) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(eqApplyMonth(applyMonth))
                .and(eqHeadquarters(headquartersCode))
                .and(eqEmployee(employeeCode))
                .and(eqInsuranceCompany(insuranceCompanyCode))
                .and(eqPolicyNumber(policyNumber));

        if ("생보".equals(insuranceType) || "life".equals(insuranceType)) {
            base.and(commissionContractUpload.insuranceCompany.startsWith("ISR1"));
        } else if ("손보".equals(insuranceType) || "nonlife".equals(insuranceType)) {
            base.and(commissionContractUpload.insuranceCompany.startsWith("ISR2"));
        }

        List<CommissionContractUpload> result = queryFactory
                .selectFrom(commissionContractUpload)
                .where(base)
                .fetch();

        log.info("[PERF] CommissionContractUpload search: {}ms, {}건",
                System.currentTimeMillis() - t0, result.size());
        return result;
    }

    private BooleanExpression eqApplyMonth(String v) {
        return (v != null && !v.isBlank()) ? commissionContractUpload.colUnnamed.eq(v) : null;
    }
    private BooleanExpression eqHeadquarters(String v) {
        return (v != null && !v.isBlank()) ? commissionContractUpload.headquartersCode.eq(v) : null;
    }
    private BooleanExpression eqEmployee(String v) {
        return (v != null && !v.isBlank()) ? commissionContractUpload.collectionEmployee.eq(v) : null;
    }
    private BooleanExpression eqInsuranceCompany(String v) {
        return (v != null && !v.isBlank()) ? commissionContractUpload.insuranceCompany.eq(v) : null;
    }
    private BooleanExpression eqPolicyNumber(String v) {
        return (v != null && !v.isBlank()) ? commissionContractUpload.policyNumber.eq(v) : null;
    }
}
