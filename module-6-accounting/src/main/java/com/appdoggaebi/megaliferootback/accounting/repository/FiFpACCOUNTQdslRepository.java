package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFpACCOUNT;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    public List<FiFpACCOUNT> search(String noEmp) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkNoEmp(noEmp));
        return queryFactory.selectFrom(fiFpACCOUNT)
                .where(conditions)
                .fetch();
    }

    public Optional<FiFpACCOUNT> findById(String noEmp) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkNoEmp(noEmp));
        FiFpACCOUNT result = queryFactory.selectFrom(fiFpACCOUNT)
                .where(conditions)
                .fetchOne();
        return Optional.ofNullable(result);
    }

    private BooleanExpression checkNoEmp(String noEmp) {
        return (noEmp != null && !noEmp.isEmpty()) ? fiFpACCOUNT.noEmp.eq(noEmp) : null;
    }
}
