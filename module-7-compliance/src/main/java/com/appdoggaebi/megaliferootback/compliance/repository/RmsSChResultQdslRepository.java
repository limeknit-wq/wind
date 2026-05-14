package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RmsSChResult;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRmsSChResult.rmsSChResult;

@Repository
public class RmsSChResultQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RmsSChResultQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RmsSChResult> findByApplyMonth(String applyMonth) {
        return queryFactory.selectFrom(rmsSChResult)
                .where(rmsSChResult.applyMonth.eq(applyMonth))
                .fetch();
    }

    public List<RmsSChResult> search(String applyMonth, String employeeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (applyMonth != null && !applyMonth.isEmpty()) {
            builder.and(rmsSChResult.applyMonth.eq(applyMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(rmsSChResult.employeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(rmsSChResult)
                .where(builder)
                .fetch();
    }
}
