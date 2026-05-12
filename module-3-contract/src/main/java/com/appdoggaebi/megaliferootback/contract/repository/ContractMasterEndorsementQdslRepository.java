package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterEndorsement;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterEndorsement.contractMasterEndorsement;

@Slf4j
@Repository
public class ContractMasterEndorsementQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractMasterEndorsementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<ContractMasterEndorsement> findByContractCode(Integer contractCode) {
        return queryFactory
                .selectFrom(contractMasterEndorsement)
                .where(contractMasterEndorsement.contractCode.eq(contractCode))
                .fetch();
    }

    public List<ContractMasterEndorsement> findByInsuranceCompanyCodeAndPolicyNumber(
            String insuranceCompanyCode, String policyNumber) {
        return queryFactory
                .selectFrom(contractMasterEndorsement)
                .where(
                        contractMasterEndorsement.insuranceCompanyCode.eq(insuranceCompanyCode),
                        contractMasterEndorsement.policyNumber.eq(policyNumber)
                )
                .fetch();
    }
}
