package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterEndorsement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterEndorsement.contractMasterEndorsement;

@Repository
public class ContractMasterEndorsementQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractMasterEndorsementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 배서 조회 — null 파라미터는 조건에서 제외
     */
    public List<ContractMasterEndorsement> search(
            Integer contractCode,
            String insuranceCompanyCode,
            String policyNumber) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkContractCode(contractCode))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber));
        return queryFactory.selectFrom(contractMasterEndorsement).where(conditions).fetch();
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkContractCode(Integer contractCode) {
        return contractCode != null
                ? contractMasterEndorsement.contractCode.eq(contractCode) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank())
                ? contractMasterEndorsement.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    private BooleanExpression checkPolicyNumber(String policyNumber) {
        return (policyNumber != null && !policyNumber.isBlank())
                ? contractMasterEndorsement.policyNumber.eq(policyNumber) : null;
    }
}
