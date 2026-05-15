package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanyJSRequest;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreInsuranceCompanyJSRequest.storeInsuranceCompanyJSRequest;

@Slf4j
@Repository
public class StoreInsuranceCompanyJSRequestQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreInsuranceCompanyJSRequestQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * Search by requestType + requestDate range.
     */
    public List<StoreInsuranceCompanyJSRequest> search(String requestType, String startDate, String endDate) {
        var builder = new com.querydsl.core.BooleanBuilder();

        builder.and(checkRequestType(requestType));
        builder.and(checkRequestDateGoe(startDate));
        builder.and(checkRequestDateLoe(endDate));

        return queryFactory.selectFrom(storeInsuranceCompanyJSRequest).where(builder).fetch();
    }

    // ── private helpers ──

    private BooleanExpression checkRequestType(String value) {
        return StringUtils.hasText(value) ? storeInsuranceCompanyJSRequest.requestType.eq(value) : null;
    }

    private BooleanExpression checkRequestDateGoe(String value) {
        if (!StringUtils.hasText(value)) return null;
        String normalized = value.replace("-", "");
        return storeInsuranceCompanyJSRequest.requestDate.goe(normalized);
    }

    private BooleanExpression checkRequestDateLoe(String value) {
        if (!StringUtils.hasText(value)) return null;
        String normalized = value.replace("-", "");
        return storeInsuranceCompanyJSRequest.requestDate.loe(normalized);
    }
}
