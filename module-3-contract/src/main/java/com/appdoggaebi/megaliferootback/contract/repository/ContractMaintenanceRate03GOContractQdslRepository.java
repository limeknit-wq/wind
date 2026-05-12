package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRate03InsuranceCompanyByGOContract;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaintenanceRate03InsuranceCompanyByGOContract.contractMaintenanceRate03InsuranceCompanyByGOContract;

@Slf4j
@Repository
public class ContractMaintenanceRate03GOContractQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractMaintenanceRate03GOContractQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<ContractMaintenanceRate03InsuranceCompanyByGOContract> findByColUnnamed(String colUnnamed) {
        return queryFactory
                .selectFrom(contractMaintenanceRate03InsuranceCompanyByGOContract)
                .where(contractMaintenanceRate03InsuranceCompanyByGOContract.colUnnamed.eq(colUnnamed))
                .fetch();
    }
}
