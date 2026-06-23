package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRate03InsuranceCompanyByGOContract;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaintenanceRate03InsuranceCompanyByGOContract.contractMaintenanceRate03InsuranceCompanyByGOContract;

@Repository
public class ContractMaintenanceRate03GOContractQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractMaintenanceRate03GOContractQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 유지율(확정) GO계약 조회 — null 파라미터는 조건에서 제외
     */
    public List<ContractMaintenanceRate03InsuranceCompanyByGOContract> search(String colUnnamed) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkColUnnamed(colUnnamed));
        return queryFactory.selectFrom(contractMaintenanceRate03InsuranceCompanyByGOContract)
                .where(conditions).fetch();
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkColUnnamed(String colUnnamed) {
        return (colUnnamed != null && !colUnnamed.isBlank())
                ? contractMaintenanceRate03InsuranceCompanyByGOContract.colUnnamed.eq(colUnnamed) : null;
    }
}
