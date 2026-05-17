package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcInquiry;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcInquiry.fcInquiry;

@Repository
public class FcInquiryQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcInquiryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcInquiry save(FcInquiry inquiry) {
        if (inquiry.getId() == null) {
            em.persist(inquiry);
            return inquiry;
        }
        return em.merge(inquiry);
    }

    public Optional<FcInquiry> findByIdAndDeletedYn(Long id, String deletedYn) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcInquiry)
                .where(fcInquiry.id.eq(id), fcInquiry.deletedYn.eq(deletedYn))
                .fetchOne());
    }

    /** 이전글 (admin 전용 — 전체 범위) */
    public Optional<FcInquiry> findPrev(Long id, String deletedYn) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcInquiry)
                .where(fcInquiry.id.lt(id), fcInquiry.deletedYn.eq(deletedYn))
                .orderBy(fcInquiry.id.desc())
                .limit(1)
                .fetchOne());
    }

    /** 다음글 (admin 전용 — 전체 범위) */
    public Optional<FcInquiry> findNext(Long id, String deletedYn) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcInquiry)
                .where(fcInquiry.id.gt(id), fcInquiry.deletedYn.eq(deletedYn))
                .orderBy(fcInquiry.id.asc())
                .limit(1)
                .fetchOne());
    }

    /** 이전글 (일반 FC — 본인 글 범위) */
    public Optional<FcInquiry> findPrevForAuthor(Long id, String authorEmployeeCode, String deletedYn) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcInquiry)
                .where(fcInquiry.id.lt(id),
                       fcInquiry.authorEmployeeCode.eq(authorEmployeeCode),
                       fcInquiry.deletedYn.eq(deletedYn))
                .orderBy(fcInquiry.id.desc())
                .limit(1)
                .fetchOne());
    }

    /** 다음글 (일반 FC — 본인 글 범위) */
    public Optional<FcInquiry> findNextForAuthor(Long id, String authorEmployeeCode, String deletedYn) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcInquiry)
                .where(fcInquiry.id.gt(id),
                       fcInquiry.authorEmployeeCode.eq(authorEmployeeCode),
                       fcInquiry.deletedYn.eq(deletedYn))
                .orderBy(fcInquiry.id.asc())
                .limit(1)
                .fetchOne());
    }

    /** 목록 (권한 + 카테고리 + 검색 + 페이지네이션). 정렬: 등록일시 DESC. */
    public Page<FcInquiry> search(boolean isAdmin, String noEmp,
                                  String category, String searchField, String keyword,
                                  Pageable pageable) {
        BooleanBuilder where = new BooleanBuilder()
                .and(notDeleted())
                .and(visibleTo(isAdmin, noEmp))
                .and(categoryEquals(category))
                .and(keywordContains(searchField, keyword));

        Long total = queryFactory.select(fcInquiry.count()).from(fcInquiry).where(where).fetchOne();
        if (total == null || total == 0L) {
            return new PageImpl<>(List.of(), pageable, 0);
        }

        List<FcInquiry> content = queryFactory
                .selectFrom(fcInquiry)
                .where(where)
                .orderBy(fcInquiry.registeredAt.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    // ─────── BooleanExpression 헬퍼 (옛 FcInquirySpecifications 흡수) ───────

    public static BooleanExpression notDeleted() {
        return fcInquiry.deletedYn.eq("F");
    }

    /** admin이면 null(전체), 일반 FC면 본인 글만. */
    public static BooleanExpression visibleTo(boolean isAdmin, String noEmp) {
        if (isAdmin) return null;
        return fcInquiry.authorEmployeeCode.eq(noEmp);
    }

    public static BooleanExpression categoryEquals(String category) {
        if (category == null || category.isBlank() || "전체".equals(category)) return null;
        return fcInquiry.category.eq(category);
    }

    public static BooleanExpression keywordContains(String searchField, String keyword) {
        if (keyword == null || keyword.isBlank()) return null;
        String f = searchField == null ? "" : searchField;
        return switch (f) {
            case "제목" -> fcInquiry.title.contains(keyword);
            case "제목+내용" -> fcInquiry.title.contains(keyword).or(fcInquiry.content.contains(keyword));
            case "작성자" -> fcInquiry.authorEmployeeCode.contains(keyword);
            default -> fcInquiry.title.contains(keyword).or(fcInquiry.authorEmployeeCode.contains(keyword));
        };
    }
}
