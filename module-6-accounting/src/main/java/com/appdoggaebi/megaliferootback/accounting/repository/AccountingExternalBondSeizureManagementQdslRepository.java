package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.AccountingExternalBondSeizureManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    public List<AccountingExternalBondSeizureManagement> search(String baseMonth, String employeeCode,
                                                                 String employeeName, String seizureStatus, String seizureType) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkBaseMonth(baseMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkSeizureStatus(seizureStatus))
                .and(checkSeizureType(seizureType));
        // employeeName is filtered in service (this table has no name column)
        return queryFactory.selectFrom(accountingExternalBondSeizureManagement)
                .where(conditions)
                .fetch();
    }

    public Optional<AccountingExternalBondSeizureManagement> findById(AccountingExternalBondSeizureManagement.Id id) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkBaseMonth(id.getBaseMonth()))
                .and(checkEmployeeCode(id.getEmployeeCode()));
        AccountingExternalBondSeizureManagement result = queryFactory.selectFrom(accountingExternalBondSeizureManagement)
                .where(conditions)
                .fetchOne();
        return Optional.ofNullable(result);
    }

    public AccountingExternalBondSeizureManagement save(AccountingExternalBondSeizureManagement entity) {
        return entityManager.merge(entity);
    }

    private BooleanExpression checkBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? accountingExternalBondSeizureManagement.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? accountingExternalBondSeizureManagement.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkSeizureStatus(String seizureStatus) {
        return (seizureStatus != null && !seizureStatus.isEmpty()) ? accountingExternalBondSeizureManagement.seizureStatus.eq(seizureStatus) : null;
    }

    private BooleanExpression checkSeizureType(String seizureType) {
        return (seizureType != null && !seizureType.isEmpty()) ? accountingExternalBondSeizureManagement.seizureType.eq(seizureType) : null;
    }
}
