package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeSurvey;
import com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeSurvey;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.Optional;

/**
 * 설계사 자가설문 저장/조회 (QueryDSL, 모든 필터는 DB WHERE절에서 처리).
 */
@Repository
public class EmployeeSurveyQdslRepository {

    private static final QEmployeeSurvey survey = QEmployeeSurvey.employeeSurvey;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeSurveyQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /** ID null → persist, 아니면 merge. */
    public EmployeeSurvey save(EmployeeSurvey e) {
        if (e.getId() == null) {
            em.persist(e);
            return e;
        }
        return em.merge(e);
    }

    /** 미삭제 단건 조회. */
    public Optional<EmployeeSurvey> findActiveById(Long id) {
        EmployeeSurvey found = queryFactory.selectFrom(survey)
                .where(survey.id.eq(id), survey.deletedYn.eq("F"))
                .fetchOne();
        return Optional.ofNullable(found);
    }

    /** 목록 조회 (성명 LIKE + 작성일 범위, 미삭제, 작성일 DESC). */
    public Page<EmployeeSurvey> searchPage(String applicantName,
                                           String writtenDateFrom, String writtenDateTo,
                                           Pageable pageable) {
        BooleanBuilder where = new BooleanBuilder();
        where.and(survey.deletedYn.eq("F"));
        where.and(nameContains(applicantName));
        where.and(writtenDateGoe(writtenDateFrom));
        where.and(writtenDateLoe(writtenDateTo));

        Long totalBoxed = queryFactory.select(survey.count())
                .from(survey)
                .where(where)
                .fetchOne();
        long total = totalBoxed == null ? 0L : totalBoxed;

        List<EmployeeSurvey> content = queryFactory.selectFrom(survey)
                .where(where)
                .orderBy(survey.writtenDate.desc(), survey.id.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    private BooleanExpression nameContains(String name) {
        return StringUtils.hasText(name) ? survey.applicantName.contains(name.trim()) : null;
    }

    private BooleanExpression writtenDateGoe(String from) {
        return StringUtils.hasText(from) ? survey.writtenDate.goe(from) : null;
    }

    private BooleanExpression writtenDateLoe(String to) {
        return StringUtils.hasText(to) ? survey.writtenDate.loe(to) : null;
    }
}
