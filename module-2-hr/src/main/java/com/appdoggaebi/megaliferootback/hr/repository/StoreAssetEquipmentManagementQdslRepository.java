package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreAssetEquipmentManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreAssetEquipmentManagement.storeAssetEquipmentManagement;

@Slf4j
@Repository
public class StoreAssetEquipmentManagementQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreAssetEquipmentManagementQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<StoreAssetEquipmentManagement> searchAll(
            String category, String categoryDetail,
            String item,
            String startDate, String endDate,
            String status) {

        BooleanBuilder builder = new BooleanBuilder();
        builder.and(categoryEq(category));
        builder.and(categoryDetailEq(categoryDetail));
        builder.and(itemEq(item));
        builder.and(statusEq(status));
        builder.and(purchaseMonthGoe(startDate));
        builder.and(purchaseMonthLoe(endDate));

        return queryFactory.selectFrom(storeAssetEquipmentManagement)
                .where(builder)
                .fetch();
    }

    // ── private helpers ──

    private BooleanExpression categoryEq(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagement.category.eq(value) : null;
    }

    private BooleanExpression categoryDetailEq(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagement.categoryDetail.eq(value) : null;
    }

    private BooleanExpression itemEq(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagement.item.eq(value) : null;
    }

    private BooleanExpression statusEq(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagement.status.eq(value) : null;
    }

    private BooleanExpression purchaseMonthGoe(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagement.colUnnamed.goe(value) : null;
    }

    private BooleanExpression purchaseMonthLoe(String value) {
        return StringUtils.hasText(value) ? storeAssetEquipmentManagement.colUnnamed.loe(value) : null;
    }
}
