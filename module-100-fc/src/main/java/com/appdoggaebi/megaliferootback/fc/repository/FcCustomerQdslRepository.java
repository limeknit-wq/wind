package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.OrderSpecifier;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcCustomer.fcCustomer;
import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcCustomerContact.fcCustomerContact;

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
     * 목록 조회 (담당자 격리 + 진행상태 탭 + DB유형 + 검색 + 태그·다중태그 + 등록일 범위 + 정렬 + 페이징).
     *
     * @param progressStatus  '전체'/null 이면 미적용
     * @param dbTypeCode      null/blank 이면 미적용
     * @param keyword         이름·휴대전화 부분일치
     * @param tag             단일 태그 (태그1/2/3 중 하나 일치)
     * @param tags            다중 태그 OR (각 태그가 태그1/2/3 중 하나라도 일치)
     * @param registeredFrom  등록일 범위 시작 (해당일 포함, 00:00:00)
     * @param registeredTo    등록일 범위 끝 (해당일 포함, 23:59:59.999)
     * @param sort            '이름순' | '최근 접촉일순' | '등록일순'(default)
     */
    public Page<FcCustomer> search(String managerEmployeeCode,
                                   String progressStatus,
                                   String dbTypeCode,
                                   String keyword,
                                   String tag,
                                   List<String> tags,
                                   LocalDate registeredFrom,
                                   LocalDate registeredTo,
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
                .and(tagsMatchesAny(tags))
                .and(registeredBetween(registeredFrom, registeredTo))
                .and(favoriteOnly(favoriteOnly));

        Long total = queryFactory.select(fcCustomer.count()).from(fcCustomer).where(where).fetchOne();
        if (total == null || total == 0L) {
            return new PageImpl<>(List.of(), pageable, 0);
        }

        // '최근 접촉일순' 은 접촉이력 MAX(접촉일시) 기준 — JPA orderBy로 subquery 정렬은 까다로워서
        // 본인 데이터 전체 ID+lastContactAt 조회 → Java 정렬 → 페이지 잘라 → ID 리스트로 entity 재조회.
        // FC 한 명당 본인 고객 수는 보통 수백~수천 → 메모리 부담 미미.
        if ("최근 접촉일순".equals(sort)) {
            return searchOrderByRecentContact(where, total, pageable);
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

    /** 최근 접촉일순 정렬 전용 페이징 (접촉이력 MAX 기반). */
    private Page<FcCustomer> searchOrderByRecentContact(BooleanBuilder where, long total, Pageable pageable) {
        // 1) 본인 + 필터 통과 고객 ID + lastContactAt 한 번에 조회 (subquery로 lastContact 계산)
        List<Tuple> all = queryFactory
                .select(
                        fcCustomer.id,
                        JPAExpressions
                                .select(fcCustomerContact.contactedAt.max())
                                .from(fcCustomerContact)
                                .where(
                                        fcCustomerContact.customerId.eq(fcCustomer.id),
                                        fcCustomerContact.deletedYn.eq("F")
                                )
                )
                .from(fcCustomer)
                .where(where)
                .fetch();

        // 2) 최근 접촉일 DESC nulls last, 동률은 id DESC
        all.sort(Comparator
                .comparing((Tuple t) -> t.get(1, LocalDateTime.class),
                        Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(t -> -t.get(fcCustomer.id)));

        // 3) 페이지 자르기
        int from = (int) Math.min(pageable.getOffset(), all.size());
        int to = Math.min(from + pageable.getPageSize(), all.size());
        List<Long> pageIds = all.subList(from, to).stream()
                .map(t -> t.get(fcCustomer.id))
                .toList();
        if (pageIds.isEmpty()) {
            return new PageImpl<>(List.of(), pageable, total);
        }

        // 4) entity 로드 후 페이지 순서 유지
        List<FcCustomer> entities = queryFactory.selectFrom(fcCustomer)
                .where(fcCustomer.id.in(pageIds))
                .fetch();
        Map<Long, FcCustomer> byId = entities.stream()
                .collect(Collectors.toMap(FcCustomer::getId, e -> e));
        List<FcCustomer> ordered = new ArrayList<>();
        for (Long id : pageIds) {
            FcCustomer e = byId.get(id);
            if (e != null) ordered.add(e);
        }
        return new PageImpl<>(ordered, pageable, total);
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

    /**
     * 통신사 upsert 매칭 — 담당자 본인 소유 + 이름 + 휴대전화(숫자만) 정확 일치.
     * phone 비교는 양쪽 모두 dash/공백 제거 후 비교 (DB 저장 포맷 무관).
     * birthDate 가 주어지면 추가 매칭 (1차에 2건 이상 나올 때 사용).
     */
    public List<FcCustomer> findOwnedByNameAndPhone(String managerEmployeeCode,
                                                     String name, String phoneDigits,
                                                     LocalDate birthDate) {
        // SQL Server REPLACE(REPLACE(REPLACE(휴대전화, '-', ''), ' ', ''), '.', '') = ?
        var phoneNormalized = com.querydsl.core.types.dsl.Expressions.stringTemplate(
                "REPLACE(REPLACE(REPLACE({0}, '-', ''), ' ', ''), '.', '')",
                fcCustomer.phone
        );
        BooleanBuilder where = new BooleanBuilder();
        where.and(notDeleted());
        where.and(fcCustomer.managerEmployeeCode.eq(managerEmployeeCode));
        where.and(fcCustomer.name.eq(name));
        where.and(phoneNormalized.eq(phoneDigits));
        if (birthDate != null) {
            where.and(fcCustomer.birthDate.eq(birthDate));
        }
        return queryFactory.selectFrom(fcCustomer).where(where).fetch();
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

    /** 다중 태그 OR — 각 태그가 태그1/2/3 어디든 하나라도 매치되면 통과. */
    public static BooleanExpression tagsMatchesAny(List<String> tags) {
        if (tags == null || tags.isEmpty()) return null;
        BooleanExpression result = null;
        for (String t : tags) {
            if (t == null || t.isBlank()) continue;
            BooleanExpression cond = fcCustomer.tag1.eq(t)
                    .or(fcCustomer.tag2.eq(t))
                    .or(fcCustomer.tag3.eq(t));
            result = (result == null) ? cond : result.or(cond);
        }
        return result;
    }

    /** 등록일 범위 [from 00:00 ~ to 23:59:59.999]. */
    public static BooleanExpression registeredBetween(LocalDate from, LocalDate to) {
        if (from == null && to == null) return null;
        LocalDateTime fromDt = (from == null) ? null : from.atStartOfDay();
        LocalDateTime toDt = (to == null) ? null : to.atTime(23, 59, 59, 999_000_000);
        if (fromDt != null && toDt != null) return fcCustomer.registeredAt.between(fromDt, toDt);
        if (fromDt != null) return fcCustomer.registeredAt.goe(fromDt);
        return fcCustomer.registeredAt.loe(toDt);
    }

    private static OrderSpecifier<?> orderBy(String sort) {
        if (sort == null) return fcCustomer.registeredAt.desc();
        return switch (sort) {
            case "이름순" -> fcCustomer.name.asc();
            case "등록일순" -> fcCustomer.registeredAt.desc();
            default -> fcCustomer.registeredAt.desc();
        };
    }
}
