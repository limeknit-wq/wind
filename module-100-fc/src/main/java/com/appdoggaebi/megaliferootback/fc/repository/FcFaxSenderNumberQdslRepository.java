package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFaxSenderNumber;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcFaxSenderNumber.fcFaxSenderNumber;

@Repository
public class FcFaxSenderNumberQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcFaxSenderNumberQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcFaxSenderNumber save(FcFaxSenderNumber e) {
        if (e.getId() == null) {
            em.persist(e);
            return e;
        }
        return em.merge(e);
    }

    /** 본인 소유 + 미삭제, 등록일시 DESC. */
    public List<FcFaxSenderNumber> listMine(String managerEmployeeCode) {
        return queryFactory.selectFrom(fcFaxSenderNumber)
                .where(
                        fcFaxSenderNumber.managerEmployeeCode.eq(managerEmployeeCode),
                        fcFaxSenderNumber.deletedYn.eq("F")
                )
                .orderBy(fcFaxSenderNumber.registeredAt.desc())
                .fetch();
    }

    /** 본인 소유 + 미삭제 + 발신번호 정확히 일치 — 발송 시 본인 소유 검증용. */
    public Optional<FcFaxSenderNumber> findOwnedBySenderNumber(String managerEmployeeCode, String senderNumber) {
        return Optional.ofNullable(queryFactory.selectFrom(fcFaxSenderNumber)
                .where(
                        fcFaxSenderNumber.managerEmployeeCode.eq(managerEmployeeCode),
                        fcFaxSenderNumber.senderNumber.eq(senderNumber),
                        fcFaxSenderNumber.deletedYn.eq("F")
                )
                .fetchOne());
    }

    /** 본인 소유 + 미삭제 1건 by id. */
    public Optional<FcFaxSenderNumber> findOwnedById(Long id, String managerEmployeeCode) {
        return Optional.ofNullable(queryFactory.selectFrom(fcFaxSenderNumber)
                .where(
                        fcFaxSenderNumber.id.eq(id),
                        fcFaxSenderNumber.managerEmployeeCode.eq(managerEmployeeCode),
                        fcFaxSenderNumber.deletedYn.eq("F")
                )
                .fetchOne());
    }
}
