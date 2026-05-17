package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPointBalance;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import org.springframework.stereotype.Repository;

import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcPointBalance.fcPointBalance;

@Repository
public class FcPointBalanceQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcPointBalanceQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcPointBalance save(FcPointBalance balance) {
        if (em.contains(balance) || em.find(FcPointBalance.class, balance.getEmployeeCode()) != null) {
            return em.merge(balance);
        }
        em.persist(balance);
        return balance;
    }

    public Optional<FcPointBalance> findById(String employeeCode) {
        return Optional.ofNullable(em.find(FcPointBalance.class, employeeCode));
    }

    /** 잔액 증감 시 비관적 락으로 동시성 보호. */
    public Optional<FcPointBalance> findWithLockByEmployeeCode(String employeeCode) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcPointBalance)
                .where(fcPointBalance.employeeCode.eq(employeeCode))
                .setLockMode(LockModeType.PESSIMISTIC_WRITE)
                .fetchOne());
    }
}
