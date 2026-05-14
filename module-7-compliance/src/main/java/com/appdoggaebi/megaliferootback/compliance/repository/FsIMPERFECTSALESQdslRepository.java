package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.FsIMPERFECTSALES;
import com.querydsl.core.BooleanBuilder;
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

    public List<FsIMPERFECTSALES> findAll() {
        return queryFactory.selectFrom(fsIMPERFECTSALES).fetch();
    }

    public List<FsIMPERFECTSALES> findByAccyymm(String accyymm) {
        return queryFactory.selectFrom(fsIMPERFECTSALES)
                .where(fsIMPERFECTSALES.accyymm.eq(accyymm))
                .fetch();
    }

    public List<FsIMPERFECTSALES> findByCdBranch(String cdBranch) {
        return queryFactory.selectFrom(fsIMPERFECTSALES)
                .where(fsIMPERFECTSALES.cdBranch.eq(cdBranch))
                .fetch();
    }

    public List<FsIMPERFECTSALES> findByAccyymmAndCdBranch(String accyymm, String cdBranch) {
        return queryFactory.selectFrom(fsIMPERFECTSALES)
                .where(fsIMPERFECTSALES.accyymm.eq(accyymm),
                       fsIMPERFECTSALES.cdBranch.eq(cdBranch))
                .fetch();
    }
}
