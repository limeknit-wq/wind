package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcReportArchive;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcReportArchive.fcReportArchive;

@Repository
public class FcReportArchiveQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcReportArchiveQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcReportArchive save(FcReportArchive e) {
        if (e.getId() == null) { em.persist(e); return e; }
        return em.merge(e);
    }

    public Optional<FcReportArchive> findOwnedById(Long id, String managerEmployeeCode) {
        return Optional.ofNullable(queryFactory.selectFrom(fcReportArchive)
                .where(
                        fcReportArchive.id.eq(id),
                        fcReportArchive.managerEmployeeCode.eq(managerEmployeeCode),
                        fcReportArchive.deletedYn.eq("F")
                )
                .fetchOne());
    }

    /**
     * 고객 상세 — 본인 담당 보고서 목록.
     * 매칭: customerId 일치 OR (이름+휴대전화 normalize 일치). 둘 다 OR 합산 (옛 보고서 자동 연결).
     * 정렬: 발급일시 DESC.
     */
    public List<FcReportArchive> findByCustomer(String managerEmployeeCode,
                                                 Long customerId, String customerName, String phoneDigits) {
        BooleanBuilder where = new BooleanBuilder();
        where.and(fcReportArchive.deletedYn.eq("F"));
        where.and(fcReportArchive.managerEmployeeCode.eq(managerEmployeeCode));

        BooleanBuilder match = new BooleanBuilder();
        if (customerId != null) {
            match.or(fcReportArchive.customerId.eq(customerId));
        }
        if (customerName != null && !customerName.isBlank() && phoneDigits != null && !phoneDigits.isBlank()) {
            match.or(fcReportArchive.customerName.eq(customerName.trim())
                    .and(fcReportArchive.customerPhone.eq(phoneDigits)));
        }
        if (!match.hasValue()) return List.of();
        where.and(match);

        return queryFactory.selectFrom(fcReportArchive)
                .where(where)
                .orderBy(fcReportArchive.issuedAt.desc())
                .fetch();
    }
}
