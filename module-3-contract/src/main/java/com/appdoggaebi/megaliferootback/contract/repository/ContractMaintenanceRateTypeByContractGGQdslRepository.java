package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRateTypeByContractGG;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaintenanceRateTypeByContractGG.contractMaintenanceRateTypeByContractGG;

@Repository
public class ContractMaintenanceRateTypeByContractGGQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractMaintenanceRateTypeByContractGGQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 유지율(고액) 조회 — null 파라미터는 조건에서 제외
     */
    public List<ContractMaintenanceRateTypeByContractGG> search(String colUnnamed) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkColUnnamed(colUnnamed));
        return queryFactory.selectFrom(contractMaintenanceRateTypeByContractGG)
                .where(conditions).fetch();
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkColUnnamed(String colUnnamed) {
        return (colUnnamed != null && !colUnnamed.isBlank())
                ? contractMaintenanceRateTypeByContractGG.colUnnamed.eq(colUnnamed) : null;
    }
}
