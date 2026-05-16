package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoCollection;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.auto.domain.entity.QAutoCollection.autoCollection;

@Slf4j
@Repository
public class AutoCollectionQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public AutoCollectionQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 수납 목록 조회 (영수일자 범위 + 계약번호 IN)
     */
    public List<AutoCollection> search(String dateFrom, String dateTo, Collection<Long> contractNumbers) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkDateValueGoe(dateFrom))
                .and(checkDateValueLoe(dateTo));

        if (contractNumbers != null && !contractNumbers.isEmpty()) {
            conditions.and(autoCollection.contractNumber.in(contractNumbers));
        }

        return queryFactory.selectFrom(autoCollection)
                .where(conditions)
                .orderBy(autoCollection.DateValue.desc())
                .fetch();
    }

    /**
     * 영수일자 범위로 수납 조회 (계약번호 제한 없음)
     */
    public List<AutoCollection> searchByDateRange(String dateFrom, String dateTo) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkDateValueGoe(dateFrom))
                .and(checkDateValueLoe(dateTo));

        return queryFactory.selectFrom(autoCollection)
                .where(conditions)
                .orderBy(autoCollection.DateValue.desc())
                .fetch();
    }

    private BooleanExpression checkDateValueGoe(String value) {
        return StringUtils.hasText(value) ? autoCollection.DateValue.goe(value) : null;
    }

    private BooleanExpression checkDateValueLoe(String value) {
        return StringUtils.hasText(value) ? autoCollection.DateValue.loe(value) : null;
    }
}
