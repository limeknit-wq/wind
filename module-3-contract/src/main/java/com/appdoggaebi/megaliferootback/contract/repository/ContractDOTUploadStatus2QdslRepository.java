package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractDOTUploadStatus2;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractDOTUploadStatus2.contractDOTUploadStatus2;

@Slf4j
@Repository
public class ContractDOTUploadStatus2QdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractDOTUploadStatus2QdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<ContractDOTUploadStatus2> findAllByOrderByModifyDateDesc() {
        return queryFactory
                .selectFrom(contractDOTUploadStatus2)
                .orderBy(contractDOTUploadStatus2.modifyDate.desc())
                .fetch();
    }
}
