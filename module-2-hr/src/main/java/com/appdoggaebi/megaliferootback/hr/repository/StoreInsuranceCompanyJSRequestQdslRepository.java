package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanyJSRequest;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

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

    public List<StoreInsuranceCompanyJSRequest> findAll() {
        return queryFactory.selectFrom(storeInsuranceCompanyJSRequest)
            .fetch();
    }

    /**
     * Search by requestType + requestDate range.
     */
    public List<StoreInsuranceCompanyJSRequest> searchAll(String requestType, String startDate, String endDate) {
        var builder = new com.querydsl.core.BooleanBuilder();
        var e = storeInsuranceCompanyJSRequest;

        if (requestType != null && !requestType.isEmpty()) builder.and(e.requestType.eq(requestType));
        if (startDate != null && !startDate.isEmpty()) {
            String from = startDate.replace("-", "");
            builder.and(e.requestDate.goe(from));
        }
        if (endDate != null && !endDate.isEmpty()) {
            String to = endDate.replace("-", "");
            builder.and(e.requestDate.loe(to));
        }

        return queryFactory.selectFrom(e).where(builder).fetch();
    }
}
