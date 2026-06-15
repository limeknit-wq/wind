package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcSurvey;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcSurvey.fcSurvey;

@Repository
public class FcSurveyQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcSurveyQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcSurvey save(FcSurvey e) {
        if (e.getId() == null) {
            em.persist(e);
            return e;
        }
        return em.merge(e);
    }

    /** 공개 진입 — 토큰으로 단건 조회 (소프트삭제 제외). 격리 검증은 호출 쪽 X (public). */
    public Optional<FcSurvey> findByToken(String token) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcSurvey)
                .where(fcSurvey.token.eq(token), fcSurvey.deletedYn.eq("F"))
                .fetchOne());
    }

    /** FC 단건 조회 — 본인 소유 + 미삭제. */
    public Optional<FcSurvey> findOwnedById(Long id, String managerEmployeeCode) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcSurvey)
                .where(
                        fcSurvey.id.eq(id),
                        fcSurvey.managerEmployeeCode.eq(managerEmployeeCode),
                        fcSurvey.deletedYn.eq("F")
                )
                .fetchOne());
    }

    /** 불러오기 매칭 — 담당자 + 이름 + 휴대전화 정확일치 + 완료. 최신 발송 순. */
    public List<FcSurvey> findOwnedCompletedByCustomer(String managerEmployeeCode,
                                                      String customerName, String phoneDigits) {
        return queryFactory.selectFrom(fcSurvey)
                .where(
                        fcSurvey.managerEmployeeCode.eq(managerEmployeeCode),
                        fcSurvey.customerName.eq(customerName),
                        fcSurvey.phone.eq(phoneDigits),
                        fcSurvey.status.eq(FcSurvey.STATUS_COMPLETED),
                        fcSurvey.deletedYn.eq("F")
                )
                .orderBy(fcSurvey.sentAt.desc())
                .fetch();
    }

    /** FC 발송 이력 페이지 — 옵션 필터. 발송일시 DESC. */
    public Page<FcSurvey> searchHistory(String managerEmployeeCode,
                                       String customerName, String phoneDigits,
                                       boolean completedOnly, Pageable pageable) {
        BooleanBuilder where = new BooleanBuilder();
        where.and(fcSurvey.managerEmployeeCode.eq(managerEmployeeCode));
        where.and(fcSurvey.deletedYn.eq("F"));
        if (customerName != null && !customerName.isBlank()) {
            where.and(fcSurvey.customerName.eq(customerName.trim()));
        }
        if (phoneDigits != null && !phoneDigits.isBlank()) {
            where.and(fcSurvey.phone.eq(phoneDigits));
        }
        if (completedOnly) {
            where.and(fcSurvey.status.eq(FcSurvey.STATUS_COMPLETED));
        }

        Long totalBoxed = queryFactory.select(fcSurvey.count())
                .from(fcSurvey)
                .where(where)
                .fetchOne();
        long total = totalBoxed == null ? 0L : totalBoxed;

        List<FcSurvey> content = queryFactory.selectFrom(fcSurvey)
                .where(where)
                .orderBy(fcSurvey.sentAt.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();
        return new PageImpl<>(content, pageable, total);
    }

    /** 스케줄러 — 만료 후보 (상태=S + 만료일시 < now + 미삭제). limit 적용. */
    public List<FcSurvey> findOverdueCandidates(LocalDateTime now, int limit) {
        return queryFactory.selectFrom(fcSurvey)
                .where(
                        fcSurvey.status.eq(FcSurvey.STATUS_SENT),
                        fcSurvey.expiresAt.lt(now),
                        fcSurvey.deletedYn.eq("F")
                )
                .limit(limit)
                .fetch();
    }
}
