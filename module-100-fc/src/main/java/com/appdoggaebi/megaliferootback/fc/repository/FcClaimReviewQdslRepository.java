package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcClaimReview;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcClaimReviewAttachment;
import com.appdoggaebi.megaliferootback.fc.domain.entity.QFcClaimReview;
import com.appdoggaebi.megaliferootback.fc.domain.entity.QFcClaimReviewAttachment;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

/** FC 청구 검토 — 본인 격리(담당자코드) 기본 적용. */
@Repository
@Transactional(readOnly = true)
public class FcClaimReviewQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;
    private static final QFcClaimReview r = QFcClaimReview.fcClaimReview;
    private static final QFcClaimReviewAttachment a = QFcClaimReviewAttachment.fcClaimReviewAttachment;

    public FcClaimReviewQdslRepository(EntityManager em) {
        this.em = em;
        this.queryFactory = new JPAQueryFactory(em);
    }

    @Transactional
    public FcClaimReview save(FcClaimReview review) {
        if (review.getId() == null) em.persist(review);
        else review = em.merge(review);
        return review;
    }

    @Transactional
    public FcClaimReviewAttachment saveAttachment(FcClaimReviewAttachment att) {
        em.persist(att);
        return att;
    }

    public List<FcClaimReviewAttachment> findAttachments(Long claimReviewId) {
        return queryFactory.selectFrom(a)
                .where(a.claimReviewId.eq(claimReviewId))
                .orderBy(a.kind.asc(), a.orderNo.asc())
                .fetch();
    }

    public Optional<FcClaimReviewAttachment> findOwnedAttachment(Long attachmentId, String managerEmployeeCode) {
        FcClaimReviewAttachment row = queryFactory.selectFrom(a)
                .join(r).on(r.id.eq(a.claimReviewId))
                .where(a.id.eq(attachmentId),
                       r.deletedYn.eq("F"),
                       r.managerEmployeeCode.eq(managerEmployeeCode))
                .fetchOne();
        return Optional.ofNullable(row);
    }

    public Optional<FcClaimReview> findOwnedById(Long id, String managerEmployeeCode) {
        FcClaimReview row = queryFactory.selectFrom(r)
                .where(r.id.eq(id),
                       r.deletedYn.eq("F"),
                       r.managerEmployeeCode.eq(managerEmployeeCode))
                .fetchOne();
        return Optional.ofNullable(row);
    }

    /** 본인 소유 + 미삭제 페이지. verdict null/blank 면 미적용. */
    public Page<FcClaimReview> search(String managerEmployeeCode, String verdict, Pageable pageable) {
        BooleanBuilder where = new BooleanBuilder();
        where.and(r.deletedYn.eq("F"));
        where.and(r.managerEmployeeCode.eq(managerEmployeeCode));
        if (verdict != null && !verdict.isBlank()) {
            where.and(r.verdict.eq(verdict.trim()));
        }
        Long totalBoxed = queryFactory.select(r.count()).from(r).where(where).fetchOne();
        long total = totalBoxed == null ? 0L : totalBoxed;

        List<FcClaimReview> content = queryFactory.selectFrom(r)
                .where(where)
                .orderBy(r.registeredAt.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();
        return new PageImpl<>(content, pageable, total);
    }
}
