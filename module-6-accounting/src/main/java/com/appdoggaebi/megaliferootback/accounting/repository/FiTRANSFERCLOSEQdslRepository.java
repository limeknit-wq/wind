package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiTRANSFERCLOSE;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QFiTRANSFERCLOSE.fiTRANSFERCLOSE;

@Repository
public class FiTRANSFERCLOSEQdslRepository {

    private final JPAQueryFactory queryFactory;

    public FiTRANSFERCLOSEQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<FiTRANSFERCLOSE> search(String accyymm) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccyymm(accyymm));
        return queryFactory.selectFrom(fiTRANSFERCLOSE)
                .where(conditions)
                .fetch();
    }

    public Optional<FiTRANSFERCLOSE> findById(FiTRANSFERCLOSE.Id id) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccyymm(id.getAccyymm()))
                .and(checkCdBranch(id.getCdBranch()));
        FiTRANSFERCLOSE result = queryFactory.selectFrom(fiTRANSFERCLOSE)
                .where(conditions)
                .fetchOne();
        return Optional.ofNullable(result);
    }

    private BooleanExpression checkAccyymm(String accyymm) {
        return accyymm != null ? fiTRANSFERCLOSE.accyymm.eq(accyymm) : null;
    }

    private BooleanExpression checkCdBranch(String cdBranch) {
        return cdBranch != null ? fiTRANSFERCLOSE.cdBranch.eq(cdBranch) : null;
    }
}
