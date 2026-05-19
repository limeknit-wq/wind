package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QCashStatementBankTransactionDetail2.cashStatementBankTransactionDetail2;

@Repository
public class CashStatementBankQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CashStatementBankQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CashStatementBankTransactionDetail2> search(
            String month, String storeCode, String transactionCategory,
            String startDate, String endDate, String accountNumber,
            String accountSubject, String voucherType) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkMonth(month))
                .and(checkStoreCode(storeCode))
                .and(checkTransactionCategory(transactionCategory))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkAccountNumber(accountNumber))
                .and(checkAccountSubject(accountSubject))
                .and(checkVoucherType(voucherType));
        return queryFactory.selectFrom(cashStatementBankTransactionDetail2)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkMonth(String month) {
        return (month != null && !month.isEmpty()) ? cashStatementBankTransactionDetail2.colUnnamed.eq(month) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? cashStatementBankTransactionDetail2.storeCode.eq(storeCode) : null;
    }

    private BooleanExpression checkTransactionCategory(String transactionCategory) {
        return (transactionCategory != null && !transactionCategory.isEmpty()) ? cashStatementBankTransactionDetail2.transactionCategory.eq(transactionCategory) : null;
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty()) ? cashStatementBankTransactionDetail2.transaction.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty()) ? cashStatementBankTransactionDetail2.transaction.loe(endDate + "9") : null;
    }

    private BooleanExpression checkAccountNumber(String accountNumber) {
        return (accountNumber != null && !accountNumber.isEmpty()) ? cashStatementBankTransactionDetail2.Code.contains(accountNumber) : null;
    }

    private BooleanExpression checkAccountSubject(String accountSubject) {
        return (accountSubject != null && !accountSubject.isEmpty()) ? cashStatementBankTransactionDetail2.colUnnamed2.eq(accountSubject) : null;
    }

    private BooleanExpression checkVoucherType(String voucherType) {
        return (voucherType != null && !voucherType.isEmpty()) ? cashStatementBankTransactionDetail2.colUnnamed5.eq(voucherType) : null;
    }
}
