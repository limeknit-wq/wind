package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreAssetEquipmentManagementBusinessD;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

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
        if (!StringUtils.hasText(affiliatedBusinessUnit)) return Collections.emptyList();
        return queryFactory.selectFrom(storeAssetEquipmentManagementBusinessD)
            .where(checkAffiliatedBusinessUnit(affiliatedBusinessUnit))
            .fetch();
    }

    /**
     * Search with org filter (descendantCodes OR empCodes) + optional filters.
     * descendantCodes: affiliatedBusinessUnit IN
     * empCodes: managerEmployeeCode IN (OR with descendantCodes)
     */
    public List<StoreAssetEquipmentManagementBusinessD> search(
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

        builder.and(checkCategory(category));
        builder.and(checkCategoryDetail(categoryDetail));
        builder.and(checkCategoryDetail2(categoryDetail2));
        builder.and(checkItem(item));
        builder.and(checkAssetNumberContains(assetNumber));
        builder.and(checkStatus(status));

        return queryFactory.selectFrom(e).where(builder).fetch();
    }

    // ── private helpers ──

    private BooleanExpression checkAffiliatedBusinessUnit(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagementBusinessD.affiliatedBusinessUnit.eq(value) : null;
    }

    private BooleanExpression checkCategory(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagementBusinessD.category.eq(value) : null;
    }

    private BooleanExpression checkCategoryDetail(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagementBusinessD.categoryDetail.eq(value) : null;
    }

    private BooleanExpression checkCategoryDetail2(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagementBusinessD.categoryDetail2.eq(value) : null;
    }

    private BooleanExpression checkItem(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagementBusinessD.item.eq(value) : null;
    }

    private BooleanExpression checkAssetNumberContains(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagementBusinessD.assetNumber.contains(value) : null;
    }

    private BooleanExpression checkStatus(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagementBusinessD.status.eq(value) : null;
    }
}
