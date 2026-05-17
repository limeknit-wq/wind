package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcInquiryReply;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcInquiryReply.fcInquiryReply;

@Repository
public class FcInquiryReplyQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcInquiryReplyQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcInquiryReply save(FcInquiryReply reply) {
        if (reply.getId() == null) {
            em.persist(reply);
            return reply;
        }
        return em.merge(reply);
    }

    /** 한 문의의 살아있는 답변 (1:1) */
    public Optional<FcInquiryReply> findByInquiryIdAndDeletedYn(Long inquiryId, String deletedYn) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcInquiryReply)
                .where(fcInquiryReply.inquiryId.eq(inquiryId), fcInquiryReply.deletedYn.eq(deletedYn))
                .fetchOne());
    }

    /** 여러 문의의 답변 일괄 조회 */
    public List<FcInquiryReply> findByInquiryIdInAndDeletedYn(Collection<Long> inquiryIds, String deletedYn) {
        if (inquiryIds == null || inquiryIds.isEmpty()) return List.of();
        return queryFactory
                .selectFrom(fcInquiryReply)
                .where(fcInquiryReply.inquiryId.in(inquiryIds), fcInquiryReply.deletedYn.eq(deletedYn))
                .fetch();
    }
}
