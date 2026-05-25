package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.OrderSpecifier;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcCustomer.fcCustomer;

@Repository
public class FcCustomerQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcCustomerQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcCustomer save(FcCustomer customer) {
        if (customer.getId() == null) {
            em.persist(customer);
            return customer;
        }
        return em.merge(customer);
    }

    /** 본인(담당자) 소유 + 미삭제 1건. 다른 FC의 행은 절대 반환 안 함. */
    public Optional<FcCustomer> findOwnedById(Long id, String managerEmployeeCode) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcCustomer)
                .where(
                        fcCustomer.id.eq(id),
                        fcCustomer.managerEmployeeCode.eq(managerEmployeeCode),
                        notDeleted()
                )
                .fetchOne());
    }

    /**
     * 목록 조회 (담당자 격리 + 진행상태 탭 + DB유형 + 검색 + 태그 + 정렬 + 페이징).
     *
     * @param progressStatus '전체'/null 이면 미적용
     * @param dbTypeCode    null/blank 이면 미적용
     * @param keyword       이름·휴대전화 부분일치 (둘 다 OR)
     * @param tag           태그1/2/3 중 하나라도 일치
     * @param sort          '이름순' | '최근 접촉일순' | '등록일순'(default)
     */
    public Page<FcCustomer> search(String managerEmployeeCode,
                                   String progressStatus,
                                   String dbTypeCode,
                                   String keyword,
                                   String tag,
                                   String sort,
                                   Boolean favoriteOnly,
                                   Pageable pageable) {
        BooleanBuilder where = new BooleanBuilder()
                .and(notDeleted())
                .and(fcCustomer.managerEmployeeCode.eq(managerEmployeeCode))
                .and(progressStatusEquals(progressStatus))
                .and(dbTypeCodeEquals(dbTypeCode))
                .and(keywordMatches(keyword))
                .and(tagMatches(tag))
                .and(favoriteOnly(favoriteOnly));

        Long total = queryFactory.select(fcCustomer.count()).from(fcCustomer).where(where).fetchOne();
        if (total == null || total == 0L) {
            return new PageImpl<>(List.of(), pageable, 0);
        }

        OrderSpecifier<?> order = orderBy(sort);

        List<FcCustomer> content = queryFactory
                .selectFrom(fcCustomer)
                .where(where)
                .orderBy(order, fcCustomer.id.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    /** 담당자별 진행상태 카운트 (탭 뱃지용). */
    public long countByStatus(String managerEmployeeCode, String progressStatus) {
        Long cnt = queryFactory.select(fcCustomer.count())
                .from(fcCustomer)
                .where(
                        notDeleted(),
                        fcCustomer.managerEmployeeCode.eq(managerEmployeeCode),
                        progressStatusEquals(progressStatus)
                )
                .fetchOne();
        return cnt == null ? 0L : cnt;
    }

    /** 담당자 즐겨찾기 카운트. */
    public long countFavorites(String managerEmployeeCode) {
        Long cnt = queryFactory.select(fcCustomer.count())
                .from(fcCustomer)
                .where(
                        notDeleted(),
                        fcCustomer.managerEmployeeCode.eq(managerEmployeeCode),
                        fcCustomer.favoriteYn.eq("T")
                )
                .fetchOne();
        return cnt == null ? 0L : cnt;
    }

    /** DB스토어 출처 중복 등록 확인 (구매 자동 등록 흐름용). */
    public Optional<FcCustomer> findByDbStoreItemId(Long dbStoreItemId) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcCustomer)
                .where(fcCustomer.dbStoreItemId.eq(dbStoreItemId), notDeleted())
                .fetchOne());
    }

    // ─────── BooleanExpression 헬퍼 ───────

    public static BooleanExpression notDeleted() {
        return fcCustomer.deletedYn.eq("F");
    }

    public static BooleanExpression progressStatusEquals(String status) {
        if (status == null || status.isBlank() || "전체".equals(status)) return null;
        return fcCustomer.progressStatus.eq(status);
    }

    public static BooleanExpression dbTypeCodeEquals(String code) {
        if (code == null || code.isBlank()) return null;
        return fcCustomer.dbTypeCode.eq(code);
    }

    public static BooleanExpression keywordMatches(String keyword) {
        if (keyword == null || keyword.isBlank()) return null;
        return fcCustomer.name.contains(keyword).or(fcCustomer.phone.contains(keyword));
    }

    public static BooleanExpression favoriteOnly(Boolean on) {
        if (on == null || !on) return null;
        return fcCustomer.favoriteYn.eq("T");
    }

    public static BooleanExpression tagMatches(String tag) {
        if (tag == null || tag.isBlank()) return null;
        return fcCustomer.tag1.eq(tag)
                .or(fcCustomer.tag2.eq(tag))
                .or(fcCustomer.tag3.eq(tag));
    }

    private static OrderSpecifier<?> orderBy(String sort) {
        if (sort == null) return fcCustomer.registeredAt.desc();
        return switch (sort) {
            case "이름순" -> fcCustomer.name.asc();
            // '최근 접촉일순'은 접촉이력 JOIN이 필요하므로 Service 레벨에서 별도 처리.
            // 여기선 fallback으로 등록일 DESC 사용.
            case "최근 접촉일순", "등록일순" -> fcCustomer.registeredAt.desc();
            default -> fcCustomer.registeredAt.desc();
        };
    }
}
