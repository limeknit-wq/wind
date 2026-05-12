package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRateTypeByContractGG;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaintenanceRateTypeByContractGG.contractMaintenanceRateTypeByContractGG;

@Slf4j
@Repository
public class ContractMaintenanceRateTypeByContractGGQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractMaintenanceRateTypeByContractGGQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<ContractMaintenanceRateTypeByContractGG> findByColUnnamed(String colUnnamed) {
        return queryFactory
                .selectFrom(contractMaintenanceRateTypeByContractGG)
                .where(contractMaintenanceRateTypeByContractGG.colUnnamed.eq(colUnnamed))
                .fetch();
    }
}
