package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFpACCOUNT;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QFiFpACCOUNT.fiFpACCOUNT;

@Repository
public class FiFpACCOUNTQdslRepository {

    private final JPAQueryFactory queryFactory;

    public FiFpACCOUNTQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<FiFpACCOUNT> findAll() {
        return queryFactory.selectFrom(fiFpACCOUNT).fetch();
    }

    public Optional<FiFpACCOUNT> findById(String noEmp) {
        FiFpACCOUNT result = queryFactory.selectFrom(fiFpACCOUNT)
                .where(fiFpACCOUNT.noEmp.eq(noEmp))
                .fetchOne();
        return Optional.ofNullable(result);
    }
}
