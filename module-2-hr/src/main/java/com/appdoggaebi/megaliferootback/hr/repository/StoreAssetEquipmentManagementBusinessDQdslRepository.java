package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreAssetEquipmentManagementBusinessD;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreAssetEquipmentManagementBusinessD.storeAssetEquipmentManagementBusinessD;

@Slf4j
@Repository
public class StoreAssetEquipmentManagementBusinessDQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreAssetEquipmentManagementBusinessDQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<StoreAssetEquipmentManagementBusinessD> findByAffiliatedBusinessUnit(String affiliatedBusinessUnit) {
        return queryFactory.selectFrom(storeAssetEquipmentManagementBusinessD)
            .where(storeAssetEquipmentManagementBusinessD.affiliatedBusinessUnit.eq(affiliatedBusinessUnit))
            .fetch();
    }

    /**
     * Search with org filter (descendantCodes OR empCodes) + optional filters.
     * descendantCodes: affiliatedBusinessUnit IN
     * empCodes: managerEmployeeCode IN (OR with descendantCodes)
     */
    public List<StoreAssetEquipmentManagementBusinessD> searchAll(
            Set<String> descendantCodes, Set<String> empCodes,
            String category, String categoryDetail, String categoryDetail2,
            String item, String assetNumber, String status) {

        var builder = new com.querydsl.core.BooleanBuilder();
        var e = storeAssetEquipmentManagementBusinessD;

        // org filter: affiliatedBusinessUnit IN descendantCodes OR managerEmployeeCode IN empCodes
        if (descendantCodes != null && !descendantCodes.isEmpty()) {
            var orgBuilder = new com.querydsl.core.BooleanBuilder();
            List<String> codeList = new ArrayList<>(descendantCodes);
            var affiliatedOr = new com.querydsl.core.BooleanBuilder();
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                affiliatedOr.or(e.affiliatedBusinessUnit.in(chunk));
            }
            orgBuilder.or(affiliatedOr);

            if (empCodes != null && !empCodes.isEmpty()) {
                List<String> empList = new ArrayList<>(empCodes);
                var empOr = new com.querydsl.core.BooleanBuilder();
                for (int i = 0; i < empList.size(); i += CHUNK_SIZE) {
                    List<String> chunk = empList.subList(i, Math.min(i + CHUNK_SIZE, empList.size()));
                    empOr.or(e.managerEmployeeCode.in(chunk));
                }
                orgBuilder.or(empOr);
            }
            builder.and(orgBuilder);
        }

        if (category != null && !category.isEmpty()) builder.and(e.category.eq(category));
        if (categoryDetail != null && !categoryDetail.isEmpty()) builder.and(e.categoryDetail.eq(categoryDetail));
        if (categoryDetail2 != null && !categoryDetail2.isEmpty()) builder.and(e.categoryDetail2.eq(categoryDetail2));
        if (item != null && !item.isEmpty()) builder.and(e.item.eq(item));
        if (assetNumber != null && !assetNumber.isEmpty()) builder.and(e.assetNumber.contains(assetNumber));
        if (status != null && !status.isEmpty()) builder.and(e.status.eq(status));

        return queryFactory.selectFrom(e).where(builder).fetch();
    }
}
