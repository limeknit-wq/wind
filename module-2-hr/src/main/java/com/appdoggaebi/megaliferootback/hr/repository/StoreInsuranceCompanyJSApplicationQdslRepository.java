package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanyJSApplication;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreInsuranceCompanyJSApplication.storeInsuranceCompanyJSApplication;

@Slf4j
@Repository
public class StoreInsuranceCompanyJSApplicationQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreInsuranceCompanyJSApplicationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * Find by serialNumber IN (chunk-aware for MSSQL 2100 limit).
     */
    public List<StoreInsuranceCompanyJSApplication> findAllById(Collection<Long> ids) {
        if (ids == null || ids.isEmpty()) return Collections.emptyList();

        List<Long> idList = new ArrayList<>(ids);
        List<StoreInsuranceCompanyJSApplication> result = new ArrayList<>();

        for (int i = 0; i < idList.size(); i += CHUNK_SIZE) {
            List<Long> chunk = idList.subList(i, Math.min(i + CHUNK_SIZE, idList.size()));
            result.addAll(
                queryFactory.selectFrom(storeInsuranceCompanyJSApplication)
                    .where(storeInsuranceCompanyJSApplication.serialNumber.in(chunk))
                    .fetch()
            );
        }
        return result;
    }
}
