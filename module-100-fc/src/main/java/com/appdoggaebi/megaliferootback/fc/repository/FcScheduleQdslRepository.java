package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcSchedule;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcSchedule.fcSchedule;

/**
 * FC 일정 QueryDSL Repository.
 *
 * 격리(소유자 검증)는 호출 측(Service)에서 employeeCode 비교로 처리.
 * 여기서는 항상 deletedYn='F' 조건 자동 적용.
 */
@Repository
public class FcScheduleQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcScheduleQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcSchedule save(FcSchedule schedule) {
        if (schedule.getId() == null) {
            em.persist(schedule);
            return schedule;
        }
        return em.merge(schedule);
    }

    public Optional<FcSchedule> findById(Long id) {
        return Optional.ofNullable(queryFactory.selectFrom(fcSchedule)
                .where(fcSchedule.id.eq(id), fcSchedule.deletedYn.eq("F"))
                .fetchOne());
    }

    /** 캘린더 범위 조회: [from, to] (inclusive). 시작시간/날짜순 정렬. */
    public List<FcSchedule> findByOwnerAndDateRange(String employeeCode, LocalDate from, LocalDate to) {
        return queryFactory.selectFrom(fcSchedule)
                .where(
                        fcSchedule.fcEmployeeCode.eq(employeeCode),
                        fcSchedule.deletedYn.eq("F"),
                        fcSchedule.scheduleDate.goe(from),
                        fcSchedule.scheduleDate.loe(to)
                )
                .orderBy(fcSchedule.scheduleDate.asc(), fcSchedule.startTime.asc().nullsFirst(), fcSchedule.id.asc())
                .fetch();
    }

    /** 특정 날짜 일정 (사이드바 "오늘의 일정"). */
    public List<FcSchedule> findByOwnerAndDate(String employeeCode, LocalDate date) {
        return queryFactory.selectFrom(fcSchedule)
                .where(
                        fcSchedule.fcEmployeeCode.eq(employeeCode),
                        fcSchedule.deletedYn.eq("F"),
                        fcSchedule.scheduleDate.eq(date)
                )
                .orderBy(fcSchedule.startTime.asc().nullsFirst(), fcSchedule.id.asc())
                .fetch();
    }

    /** 특정 고객에 연결된 일정 — 고객 상세 페이지 등에서 활용 (P2). */
    public List<FcSchedule> findByCustomerId(Long customerId, String employeeCode) {
        return queryFactory.selectFrom(fcSchedule)
                .where(
                        fcSchedule.customerId.eq(customerId),
                        fcSchedule.fcEmployeeCode.eq(employeeCode),
                        fcSchedule.deletedYn.eq("F")
                )
                .orderBy(fcSchedule.scheduleDate.desc(), fcSchedule.startTime.desc().nullsLast())
                .fetch();
    }

    /** 오늘 일정 있는 고객 ID 집합 (customer list 응답 "오늘 연락=일정" 뱃지용). */
    public List<Long> findCustomerIdsWithTodaySchedule(String employeeCode, LocalDate today) {
        return queryFactory.select(fcSchedule.customerId).distinct()
                .from(fcSchedule)
                .where(
                        fcSchedule.fcEmployeeCode.eq(employeeCode),
                        fcSchedule.deletedYn.eq("F"),
                        fcSchedule.scheduleDate.eq(today),
                        fcSchedule.customerId.isNotNull()
                )
                .fetch();
    }
}
