package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRate03InsuranceCompanyBy;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaintenanceRate03InsuranceCompanyBy.contractMaintenanceRate03InsuranceCompanyBy;

@Slf4j
@Repository
public class ContractMaintenanceRate03QdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractMaintenanceRate03QdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<ContractMaintenanceRate03InsuranceCompanyBy> findByColUnnamed(String colUnnamed) {
        return queryFactory
                .selectFrom(contractMaintenanceRate03InsuranceCompanyBy)
                .where(contractMaintenanceRate03InsuranceCompanyBy.colUnnamed.eq(colUnnamed))
                .fetch();
    }
}
