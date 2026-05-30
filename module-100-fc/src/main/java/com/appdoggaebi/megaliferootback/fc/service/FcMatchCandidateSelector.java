package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.querydsl.core.Tuple;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcCustomer.fcCustomer;
import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcCustomerContact.fcCustomerContact;

/**
 * "오늘의 추천 고객 1명" 선정기.
 *
 * <p>본인 (담당자코드=noEmp + 삭제여부='F') 고객 전체에 대해 룰베이스 점수를
 * 계산해 최고점 1명 반환. 동점 시 customerId 가장 큰 (최근 등록) 우선.
 *
 * <p>본인 고객 0건이면 {@link Optional#empty()} — 카드 빈 상태. 점수가 모두
 * 음수/최소여도 max 한 명은 무조건 반환 (사용자 요구).
 *
 * <p>쿼리 1회: FcCustomer + (subquery: 최근 접촉 1건 시간) + (subquery: 30일 접촉 카운트).
 * 사원당 100~1000명 가정 시 50~500ms 예상. lazy 호출이라 사용자 체감 0.
 */
@Component
public class FcMatchCandidateSelector {

    private final JPAQueryFactory queryFactory;
    private final FcMatchScoreCalculator calculator;

    public FcMatchCandidateSelector(EntityManager em, FcMatchScoreCalculator calculator) {
        this.queryFactory = new JPAQueryFactory(em);
        this.calculator = calculator;
    }

    public Optional<Long> pickTopCustomerId(String managerEmployeeCode) {
        LocalDateTime thirtyDaysAgo = LocalDateTime.now().minusDays(30);

        // 본인 고객 + 각 고객의 최근 접촉 시각 + 30일 접촉 카운트
        // (서브쿼리 2개를 select 절에 — N+1 회피)
        List<Tuple> rows = queryFactory
                .select(
                        fcCustomer.id,
                        fcCustomer.progressStatus,
                        fcCustomer.favoriteYn,
                        JPAExpressions.select(fcCustomerContact.contactedAt.max())
                                .from(fcCustomerContact)
                                .where(
                                        fcCustomerContact.customerId.eq(fcCustomer.id),
                                        fcCustomerContact.deletedYn.eq("F")
                                ),
                        JPAExpressions.select(fcCustomerContact.id.count())
                                .from(fcCustomerContact)
                                .where(
                                        fcCustomerContact.customerId.eq(fcCustomer.id),
                                        fcCustomerContact.deletedYn.eq("F"),
                                        fcCustomerContact.contactedAt.goe(thirtyDaysAgo)
                                )
                )
                .from(fcCustomer)
                .where(
                        fcCustomer.managerEmployeeCode.eq(managerEmployeeCode),
                        fcCustomer.deletedYn.eq("F")
                )
                .fetch();

        if (rows.isEmpty()) return Optional.empty();

        Long bestId = null;
        int bestScore = Integer.MIN_VALUE;
        for (Tuple r : rows) {
            Long id = r.get(0, Long.class);
            String progress = r.get(1, String.class);
            String favorite = r.get(2, String.class);
            LocalDateTime lastContactAt = r.get(3, LocalDateTime.class);
            Long count30d = r.get(4, Long.class);
            int score = calculator.compute(progress, lastContactAt,
                    count30d == null ? 0 : count30d.intValue(),
                    "T".equals(favorite));
            // 동점 시 customerId 큰 게 이김 (>= 로 갱신)
            if (score > bestScore || (score == bestScore && id != null && bestId != null && id > bestId)) {
                bestScore = score;
                bestId = id;
            }
        }
        return Optional.ofNullable(bestId);
    }

    /** 고객 단건 fetch + 본인 소유 검증 (변경 팝업에서 사용). */
    public Optional<FcCustomer> findOwnedCustomer(String managerEmployeeCode, Long customerId) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcCustomer)
                .where(
                        fcCustomer.id.eq(customerId),
                        fcCustomer.managerEmployeeCode.eq(managerEmployeeCode),
                        fcCustomer.deletedYn.eq("F")
                )
                .fetchOne());
    }
}
