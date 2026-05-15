package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.FsIMPERFECTSALES;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QFsIMPERFECTSALES.fsIMPERFECTSALES;

@Repository
public class FsIMPERFECTSALESQdslRepository {

    private final JPAQueryFactory queryFactory;

    public FsIMPERFECTSALESQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<FsIMPERFECTSALES> search(String accyymm, String cdBranch) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccyymm(accyymm))
                .and(checkCdBranch(cdBranch));
        return queryFactory.selectFrom(fsIMPERFECTSALES)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkAccyymm(String accyymm) {
        return (accyymm != null && !accyymm.isEmpty()) ? fsIMPERFECTSALES.accyymm.eq(accyymm) : null;
    }

    private BooleanExpression checkCdBranch(String cdBranch) {
        return (cdBranch != null && !cdBranch.isEmpty()) ? fsIMPERFECTSALES.cdBranch.eq(cdBranch) : null;
    }
}
