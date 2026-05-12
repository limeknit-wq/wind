package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoBGGJ;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.auto.domain.entity.QAutoBGGJ.autoBGGJ;

@Repository
public class AutoBGGJQdslRepository {

    private final JPAQueryFactory queryFactory;

    public AutoBGGJQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<AutoBGGJ> findWithFilters(
            String startDate, String endDate,
            String fcCode, String insuranceType,
            String searchType, String searchValue) {

        BooleanBuilder builder = new BooleanBuilder();

        if (startDate != null && !startDate.isEmpty()) {
            builder.and(autoBGGJ.DateValue.goe(startDate));
        }
        if (endDate != null && !endDate.isEmpty()) {
            builder.and(autoBGGJ.DateValue.loe(endDate));
        }
        if (insuranceType != null && !insuranceType.isEmpty()) {
            builder.and(autoBGGJ.insurance.eq(insuranceType));
        }
        if (searchType != null && searchValue != null && !searchValue.isEmpty()) {
            switch (searchType) {
                case "피보험자번호" -> builder.and(autoBGGJ.insuredNumber.contains(searchValue));
                case "피보험자명" -> builder.and(autoBGGJ.insuredName.contains(searchValue));
                case "차량번호" -> builder.and(autoBGGJ.vehicleNumber.contains(searchValue));
            }
        }

        return queryFactory.selectFrom(autoBGGJ)
                .where(builder)
                .orderBy(autoBGGJ.DateValue.desc())
                .fetch();
    }
}
