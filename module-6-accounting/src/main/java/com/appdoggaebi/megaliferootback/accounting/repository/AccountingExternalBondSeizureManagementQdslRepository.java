package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.AccountingExternalBondSeizureManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QAccountingExternalBondSeizureManagement.accountingExternalBondSeizureManagement;

@Repository
public class AccountingExternalBondSeizureManagementQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager entityManager;

    public AccountingExternalBondSeizureManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.entityManager = em;
    }

    public List<AccountingExternalBondSeizureManagement> search(String baseMonth, String employeeCode, String seizureStatus, String seizureType) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(accountingExternalBondSeizureManagement.baseMonth.eq(baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(accountingExternalBondSeizureManagement.employeeCode.eq(employeeCode));
        }
        if (seizureStatus != null && !seizureStatus.isEmpty()) {
            builder.and(accountingExternalBondSeizureManagement.seizureStatus.eq(seizureStatus));
        }
        if (seizureType != null && !seizureType.isEmpty()) {
            builder.and(accountingExternalBondSeizureManagement.seizureType.eq(seizureType));
        }

        return queryFactory.selectFrom(accountingExternalBondSeizureManagement)
                .where(builder)
                .fetch();
    }

    public List<AccountingExternalBondSeizureManagement> findByBaseMonth(String baseMonth) {
        return queryFactory.selectFrom(accountingExternalBondSeizureManagement)
                .where(accountingExternalBondSeizureManagement.baseMonth.eq(baseMonth))
                .fetch();
    }

    public List<AccountingExternalBondSeizureManagement> findByEmployeeCode(String employeeCode) {
        return queryFactory.selectFrom(accountingExternalBondSeizureManagement)
                .where(accountingExternalBondSeizureManagement.employeeCode.eq(employeeCode))
                .fetch();
    }

    public Optional<AccountingExternalBondSeizureManagement> findById(AccountingExternalBondSeizureManagement.Id id) {
        AccountingExternalBondSeizureManagement result = queryFactory.selectFrom(accountingExternalBondSeizureManagement)
                .where(accountingExternalBondSeizureManagement.baseMonth.eq(id.getBaseMonth()),
                       accountingExternalBondSeizureManagement.employeeCode.eq(id.getEmployeeCode()))
                .fetchOne();
        return Optional.ofNullable(result);
    }

    public AccountingExternalBondSeizureManagement save(AccountingExternalBondSeizureManagement entity) {
        return entityManager.merge(entity);
    }

}
