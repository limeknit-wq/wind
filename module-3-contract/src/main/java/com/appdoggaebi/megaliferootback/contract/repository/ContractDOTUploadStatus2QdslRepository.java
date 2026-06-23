package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractDOTUploadStatus2;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractDOTUploadStatus2.contractDOTUploadStatus2;

@Repository
public class ContractDOTUploadStatus2QdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractDOTUploadStatus2QdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * DOT업로드현황 전체 조회 — 수정일자 내림차순
     */
    public List<ContractDOTUploadStatus2> search() {
        BooleanBuilder conditions = new BooleanBuilder();
        return queryFactory
                .selectFrom(contractDOTUploadStatus2)
                .where(conditions)
                .orderBy(contractDOTUploadStatus2.modifyDate.desc())
                .fetch();
    }
}
