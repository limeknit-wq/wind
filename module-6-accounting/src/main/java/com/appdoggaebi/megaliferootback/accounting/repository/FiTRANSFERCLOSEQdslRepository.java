package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiTRANSFERCLOSE;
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

    public List<FiTRANSFERCLOSE> findByAccyymm(String accyymm) {
        return queryFactory.selectFrom(fiTRANSFERCLOSE)
                .where(fiTRANSFERCLOSE.accyymm.eq(accyymm))
                .fetch();
    }

    public Optional<FiTRANSFERCLOSE> findById(FiTRANSFERCLOSE.Id id) {
        FiTRANSFERCLOSE result = queryFactory.selectFrom(fiTRANSFERCLOSE)
                .where(fiTRANSFERCLOSE.accyymm.eq(id.getAccyymm()),
                       fiTRANSFERCLOSE.cdBranch.eq(id.getCdBranch()))
                .fetchOne();
        return Optional.ofNullable(result);
    }
}
