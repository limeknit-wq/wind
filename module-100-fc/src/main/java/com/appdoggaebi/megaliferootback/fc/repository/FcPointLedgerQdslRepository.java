package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPointLedger;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPointLedgerType;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcPointLedger.fcPointLedger;

@Repository
public class FcPointLedgerQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcPointLedgerQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcPointLedger save(FcPointLedger ledger) {
        if (ledger.getId() == null) {
            em.persist(ledger);
            return ledger;
        }
        return em.merge(ledger);
    }

    public Page<FcPointLedger> findByEmployeeCodeOrderByIdDesc(String employeeCode, Pageable pageable) {
        Long total = queryFactory.select(fcPointLedger.count())
                .from(fcPointLedger)
                .where(fcPointLedger.employeeCode.eq(employeeCode))
                .fetchOne();
        if (total == null || total == 0L) {
            return new PageImpl<>(List.of(), pageable, 0);
        }
        List<FcPointLedger> content = queryFactory
                .selectFrom(fcPointLedger)
                .where(fcPointLedger.employeeCode.eq(employeeCode))
                .orderBy(fcPointLedger.id.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();
        return new PageImpl<>(content, pageable, total);
    }

    /** 동일 결제건에 대해 같은 구분의 원장 존재 여부 (웹훅 중복 처리 방지). */
    public boolean existsByPaymentIdAndType(Long paymentId, FcPointLedgerType type) {
        Integer one = queryFactory.selectOne()
                .from(fcPointLedger)
                .where(fcPointLedger.paymentId.eq(paymentId), fcPointLedger.type.eq(type))
                .fetchFirst();
        return one != null;
    }
}
