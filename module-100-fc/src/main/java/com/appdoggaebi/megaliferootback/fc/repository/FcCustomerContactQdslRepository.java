package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerContact;
import com.querydsl.core.Tuple;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcCustomerContact.fcCustomerContact;

@Repository
public class FcCustomerContactQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcCustomerContactQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcCustomerContact save(FcCustomerContact contact) {
        if (contact.getId() == null) {
            em.persist(contact);
            return contact;
        }
        return em.merge(contact);
    }

    /** 고객 1명의 접촉 타임라인 (최신순 정렬은 호출자가, 여기선 오래된 → 최신 ASC 반환 — UI 스크롤 자연순). */
    public List<FcCustomerContact> findByCustomerIdAsc(Long customerId) {
        return queryFactory.selectFrom(fcCustomerContact)
                .where(
                        fcCustomerContact.customerId.eq(customerId),
                        fcCustomerContact.deletedYn.eq("F")
                )
                .orderBy(fcCustomerContact.contactedAt.asc(), fcCustomerContact.id.asc())
                .fetch();
    }

    public Optional<FcCustomerContact> findById(Long id) {
        return Optional.ofNullable(queryFactory.selectFrom(fcCustomerContact)
                .where(fcCustomerContact.id.eq(id), fcCustomerContact.deletedYn.eq("F"))
                .fetchOne());
    }

    /**
     * 여러 고객의 MAX(접촉일시) 배치 조회 (목록 응답의 recentContactAt 채우기).
     * @return customerId → 최근 접촉일시
     */
    public Map<Long, LocalDateTime> findLastContactedAtByCustomerIds(List<Long> customerIds) {
        if (customerIds == null || customerIds.isEmpty()) return Collections.emptyMap();
        List<Tuple> rows = queryFactory.select(
                        fcCustomerContact.customerId,
                        fcCustomerContact.contactedAt.max()
                )
                .from(fcCustomerContact)
                .where(
                        fcCustomerContact.customerId.in(customerIds),
                        fcCustomerContact.deletedYn.eq("F")
                )
                .groupBy(fcCustomerContact.customerId)
                .fetch();
        Map<Long, LocalDateTime> map = new HashMap<>();
        for (Tuple t : rows) {
            Long cid = t.get(fcCustomerContact.customerId);
            LocalDateTime at = t.get(fcCustomerContact.contactedAt.max());
            if (cid != null) map.put(cid, at);
        }
        return map;
    }

    /**
     * 여러 고객의 '오늘 접촉유형' 배치 조회 (목록 응답의 todayContact 의 일정 외 부분 보조용 — 현재는 미사용 슬롯).
     * 오늘 INSERT된 접촉이력 중 가장 마지막 유형. 없으면 entry 없음.
     */
    public Map<Long, String> findTodayContactTypeByCustomerIds(List<Long> customerIds) {
        if (customerIds == null || customerIds.isEmpty()) return Collections.emptyMap();
        LocalDateTime startOfDay = LocalDate.now().atStartOfDay();
        LocalDateTime startOfTomorrow = startOfDay.plusDays(1);

        List<FcCustomerContact> rows = queryFactory.selectFrom(fcCustomerContact)
                .where(
                        fcCustomerContact.customerId.in(customerIds),
                        fcCustomerContact.deletedYn.eq("F"),
                        fcCustomerContact.contactedAt.goe(startOfDay),
                        fcCustomerContact.contactedAt.lt(startOfTomorrow)
                )
                .orderBy(fcCustomerContact.contactedAt.desc())
                .fetch();
        Map<Long, String> map = new HashMap<>();
        for (FcCustomerContact c : rows) {
            // 가장 최신만 유지 (이미 desc 정렬이므로 첫 등장만 put)
            map.putIfAbsent(c.getCustomerId(), c.getContactType());
        }
        return map;
    }
}
