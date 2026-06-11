package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFaxClaim;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFaxClaimAttachment;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcFaxClaim.fcFaxClaim;
import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcFaxClaimAttachment.fcFaxClaimAttachment;

@Repository
public class FcFaxClaimQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcFaxClaimQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcFaxClaim save(FcFaxClaim e) {
        if (e.getId() == null) { em.persist(e); return e; }
        return em.merge(e);
    }

    public FcFaxClaimAttachment saveAttachment(FcFaxClaimAttachment a) {
        if (a.getId() == null) { em.persist(a); return a; }
        return em.merge(a);
    }

    /** ID 만으로 조회 — 비동기 백그라운드 갱신 전용 (담당자 검증 우회). 외부 노출 금지. */
    public Optional<FcFaxClaim> findByIdSystem(Long id) {
        return Optional.ofNullable(em.find(FcFaxClaim.class, id));
    }

    /** 팝빌 receiptNum(외부전송ID)으로 조회 — webhook 콜백 전용. 격리 우회 system 메서드. */
    public Optional<FcFaxClaim> findByExternalIdSystem(String externalId) {
        return Optional.ofNullable(queryFactory.selectFrom(fcFaxClaim)
                .where(
                        fcFaxClaim.externalId.eq(externalId),
                        fcFaxClaim.deletedYn.eq("F")
                )
                .fetchFirst());
    }

    /**
     * "전송중" 상태로 멈춰있는 행들 — webhook 실패 또는 timeout 케이스용.
     * 등록 후 일정 시간 (예: 5분) 이상 지났고 24시간 이내인 행만 대상.
     * 24h 이상은 manual review (스케줄러 spam 방지).
     */
    public List<FcFaxClaim> findStaleSending(java.time.LocalDateTime olderThan, java.time.LocalDateTime newerThan, int limit) {
        return queryFactory.selectFrom(fcFaxClaim)
                .where(
                        fcFaxClaim.statusKor.eq("전송중"),
                        fcFaxClaim.externalId.isNotNull(),
                        fcFaxClaim.deletedYn.eq("F"),
                        fcFaxClaim.registeredAt.lt(olderThan),
                        fcFaxClaim.registeredAt.gt(newerThan)
                )
                .orderBy(fcFaxClaim.registeredAt.asc())
                .limit(limit)
                .fetch();
    }

    public Optional<FcFaxClaim> findOwnedById(Long id, String managerEmployeeCode) {
        return Optional.ofNullable(queryFactory.selectFrom(fcFaxClaim)
                .where(
                        fcFaxClaim.id.eq(id),
                        fcFaxClaim.managerEmployeeCode.eq(managerEmployeeCode),
                        fcFaxClaim.deletedYn.eq("F")
                )
                .fetchOne());
    }

    /** 본인 소유 + 미삭제 페이지. keyword 는 고객명/수신처 contains, status 는 statusKor 정확 일치. 정렬: 등록일시 DESC. */
    public Page<FcFaxClaim> search(String managerEmployeeCode, String keyword, String status, Pageable pageable) {
        BooleanBuilder where = buildSearchWhere(managerEmployeeCode, keyword, status);
        Long totalBoxed = queryFactory.select(fcFaxClaim.count())
                .from(fcFaxClaim).where(where).fetchOne();
        long total = totalBoxed == null ? 0L : totalBoxed;

        List<FcFaxClaim> content = queryFactory.selectFrom(fcFaxClaim)
                .where(where)
                .orderBy(fcFaxClaim.registeredAt.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();
        return new PageImpl<>(content, pageable, total);
    }

    /** 엑셀 export 용 — 본인 소유 + 미삭제 전체 (페이지 없이). */
    public List<FcFaxClaim> searchAll(String managerEmployeeCode, String keyword, String status) {
        BooleanBuilder where = buildSearchWhere(managerEmployeeCode, keyword, status);
        return queryFactory.selectFrom(fcFaxClaim)
                .where(where)
                .orderBy(fcFaxClaim.registeredAt.desc())
                .fetch();
    }

    private BooleanBuilder buildSearchWhere(String managerEmployeeCode, String keyword, String status) {
        BooleanBuilder where = new BooleanBuilder();
        where.and(fcFaxClaim.deletedYn.eq("F"));
        where.and(fcFaxClaim.managerEmployeeCode.eq(managerEmployeeCode));
        if (keyword != null && !keyword.isBlank()) {
            String kw = keyword.trim();
            where.and(fcFaxClaim.customerName.contains(kw).or(fcFaxClaim.recipient.contains(kw)));
        }
        if (status != null && !status.isBlank()) {
            where.and(fcFaxClaim.statusKor.eq(status.trim()));
        }
        return where;
    }

    public List<FcFaxClaimAttachment> findAttachments(Long faxClaimId) {
        return queryFactory.selectFrom(fcFaxClaimAttachment)
                .where(fcFaxClaimAttachment.faxClaimId.eq(faxClaimId))
                .orderBy(fcFaxClaimAttachment.orderNo.asc())
                .fetch();
    }

    /** 본인 소유 검증 포함된 첨부 단건 조회 — presigned URL 발급 전 권한 체크. */
    public Optional<FcFaxClaimAttachment> findOwnedAttachment(Long attachmentId, String managerEmployeeCode) {
        FcFaxClaimAttachment row = queryFactory.selectFrom(fcFaxClaimAttachment)
                .join(fcFaxClaim).on(fcFaxClaim.id.eq(fcFaxClaimAttachment.faxClaimId))
                .where(fcFaxClaimAttachment.id.eq(attachmentId),
                       fcFaxClaim.deletedYn.eq("F"),
                       fcFaxClaim.managerEmployeeCode.eq(managerEmployeeCode))
                .fetchOne();
        return Optional.ofNullable(row);
    }

    public int countAttachments(Long faxClaimId) {
        Long c = queryFactory.select(fcFaxClaimAttachment.count())
                .from(fcFaxClaimAttachment)
                .where(fcFaxClaimAttachment.faxClaimId.eq(faxClaimId))
                .fetchOne();
        return c == null ? 0 : c.intValue();
    }
}
