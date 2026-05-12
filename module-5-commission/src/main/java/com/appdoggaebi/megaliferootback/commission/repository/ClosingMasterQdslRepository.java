package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.ClosingMaster;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QClosingMaster.closingMaster;

@Repository
public class ClosingMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ClosingMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<ClosingMaster> findAll() {
        return queryFactory.selectFrom(closingMaster).fetch();
    }

    public List<ClosingMaster> findByClosingMonth(String closingMonth) {
        return queryFactory.selectFrom(closingMaster)
                .where(closingMaster.closingMonth.eq(closingMonth))
                .fetch();
    }

    public List<ClosingMaster> findByHeadquartersCode(String headquartersCode) {
        return queryFactory.selectFrom(closingMaster)
                .where(closingMaster.headquartersCode.eq(headquartersCode))
                .fetch();
    }

    public List<ClosingMaster> findByClosingMonthAndHeadquartersCode(String closingMonth, String headquartersCode) {
        return queryFactory.selectFrom(closingMaster)
                .where(closingMaster.closingMonth.eq(closingMonth),
                       closingMaster.headquartersCode.eq(headquartersCode))
                .fetch();
    }
}
