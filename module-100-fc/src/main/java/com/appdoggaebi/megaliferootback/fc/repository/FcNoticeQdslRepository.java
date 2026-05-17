package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcNotice;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.CaseBuilder;
import com.querydsl.core.types.dsl.NumberExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcNotice.fcNotice;

@Repository
public class FcNoticeQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcNoticeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcNotice save(FcNotice notice) {
        if (notice.getId() == null) {
            em.persist(notice);
            return notice;
        }
        return em.merge(notice);
    }

    public Optional<FcNotice> findByIdAndDeletedYn(Long id, String deletedYn) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcNotice)
                .where(fcNotice.id.eq(id), fcNotice.deletedYn.eq(deletedYn))
                .fetchOne());
    }

    public Optional<FcNotice> findPrev(Long id, String deletedYn) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcNotice)
                .where(fcNotice.id.lt(id), fcNotice.deletedYn.eq(deletedYn))
                .orderBy(fcNotice.id.desc())
                .limit(1)
                .fetchOne());
    }

    public Optional<FcNotice> findNext(Long id, String deletedYn) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcNotice)
                .where(fcNotice.id.gt(id), fcNotice.deletedYn.eq(deletedYn))
                .orderBy(fcNotice.id.asc())
                .limit(1)
                .fetchOne());
    }

    public Page<FcNotice> search(String category, String searchField, String keyword, Pageable pageable) {
        BooleanBuilder where = new BooleanBuilder()
                .and(notDeleted())
                .and(categoryEquals(category))
                .and(keywordContains(searchField, keyword));

        Long total = queryFactory.select(fcNotice.count()).from(fcNotice).where(where).fetchOne();
        if (total == null || total == 0L) {
            return new PageImpl<>(List.of(), pageable, 0);
        }

        NumberExpression<Integer> pinOrder = new CaseBuilder()
                .when(fcNotice.importance.eq("중요")).then(0)
                .otherwise(1);

        List<FcNotice> content = queryFactory
                .selectFrom(fcNotice)
                .where(where)
                .orderBy(pinOrder.asc(), fcNotice.registeredAt.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    // ─────── BooleanExpression 헬퍼 (옛 FcNoticeSpecifications 흡수) ───────

    public static BooleanExpression notDeleted() {
        return fcNotice.deletedYn.eq("F");
    }

    public static BooleanExpression categoryEquals(String category) {
        if (category == null || category.isBlank() || "전체".equals(category)) return null;
        return fcNotice.category.eq(category);
    }

    public static BooleanExpression keywordContains(String searchField, String keyword) {
        if (keyword == null || keyword.isBlank()) return null;
        String field = searchField == null ? "" : searchField;
        return switch (field) {
            case "제목" -> fcNotice.title.contains(keyword);
            case "제목+내용" -> fcNotice.title.contains(keyword).or(fcNotice.content.contains(keyword));
            case "작성자" -> fcNotice.authorDepartment.contains(keyword);
            default -> fcNotice.title.contains(keyword).or(fcNotice.authorDepartment.contains(keyword));
        };
    }
}
