package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcInsurerNumber;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcInsurerNumber.fcInsurerNumber;

@Repository
public class FcInsurerNumberQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcInsurerNumberQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcInsurerNumber save(FcInsurerNumber e) {
        if (e.getId() == null) {
            em.persist(e);
            return e;
        }
        return em.merge(e);
    }

    /** 본인 소유 + 미삭제 1건. 다른 FC 의 행은 절대 반환 안 함. */
    public Optional<FcInsurerNumber> findOwnedById(Long id, String managerEmployeeCode) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcInsurerNumber)
                .where(
                        fcInsurerNumber.id.eq(id),
                        fcInsurerNumber.managerEmployeeCode.eq(managerEmployeeCode),
                        fcInsurerNumber.deletedYn.eq("F")
                )
                .fetchOne());
    }

    /**
     * 본인 소유 + 미삭제 페이지. keyword 가 있으면 보험사 contains.
     * 정렬: 등록일시 DESC.
     */
    public Page<FcInsurerNumber> search(String managerEmployeeCode, String keyword, Pageable pageable) {
        BooleanBuilder where = new BooleanBuilder();
        where.and(fcInsurerNumber.deletedYn.eq("F"));
        where.and(fcInsurerNumber.managerEmployeeCode.eq(managerEmployeeCode));
        if (keyword != null && !keyword.isBlank()) {
            where.and(fcInsurerNumber.insurer.contains(keyword.trim()));
        }
        Long totalBoxed = queryFactory.select(fcInsurerNumber.count())
                .from(fcInsurerNumber)
                .where(where)
                .fetchOne();
        long total = totalBoxed == null ? 0L : totalBoxed;

        List<FcInsurerNumber> content = queryFactory.selectFrom(fcInsurerNumber)
                .where(where)
                .orderBy(fcInsurerNumber.registeredAt.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();
        return new PageImpl<>(content, pageable, total);
    }
}
