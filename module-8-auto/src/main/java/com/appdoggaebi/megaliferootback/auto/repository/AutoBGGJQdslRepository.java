package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoBGGJ;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    /**
     * 비교견적 목록 조회 (필터 조건 적용)
     */
    public List<AutoBGGJ> search(
            String startDate, String endDate,
            String insuranceType,
            String searchType, String searchValue) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkInsuranceType(insuranceType))
                .and(checkSearch(searchType, searchValue));

        return queryFactory.selectFrom(autoBGGJ)
                .where(conditions)
                .orderBy(autoBGGJ.DateValue.desc())
                .fetch();
    }

    // --- private null-safe check methods ---

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty()) ? autoBGGJ.DateValue.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty()) ? autoBGGJ.DateValue.loe(endDate) : null;
    }

    private BooleanExpression checkInsuranceType(String insuranceType) {
        return (insuranceType != null && !insuranceType.isEmpty()) ? autoBGGJ.insurance.eq(insuranceType) : null;
    }

    private BooleanExpression checkSearch(String searchType, String searchValue) {
        if (searchType == null || searchValue == null || searchValue.isEmpty()) {
            return null;
        }
        return switch (searchType) {
            case "피보험자번호" -> autoBGGJ.insuredNumber.contains(searchValue);
            case "피보험자명" -> autoBGGJ.insuredName.contains(searchValue);
            case "차량번호" -> autoBGGJ.vehicleNumber.contains(searchValue);
            default -> null;
        };
    }
}
