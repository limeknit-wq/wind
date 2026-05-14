package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationTaxGSS;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QHJDeclarationTaxGSS.hJDeclarationTaxGSS;

@Repository
public class HJDeclarationTaxGSSQdslRepository {

    private final JPAQueryFactory queryFactory;

    public HJDeclarationTaxGSSQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<HJDeclarationTaxGSS> findByConfirmedMonth(String confirmedMonth) {
        return queryFactory.selectFrom(hJDeclarationTaxGSS)
                .where(hJDeclarationTaxGSS.colUnnamed.eq(confirmedMonth))
                .fetch();
    }

    public List<HJDeclarationTaxGSS> findByConfirmedMonthAndStoreCode(String confirmedMonth, String storeCode) {
        return queryFactory.selectFrom(hJDeclarationTaxGSS)
                .where(hJDeclarationTaxGSS.colUnnamed.eq(confirmedMonth),
                       hJDeclarationTaxGSS.storeCode.eq(storeCode))
                .fetch();
    }

    /**
     * @param uploadType "hq" → 점포코드=0000000000 (본사업로드), "bu" → 점포코드≠0000000000 (사업단업로드), null → 전체
     */
    public List<HJDeclarationTaxGSS> findByConfirmedMonthWithDateRange(
            String confirmedMonth, String storeCode, String startDate, String endDate,
            String uploadType) {
        BooleanBuilder builder = new BooleanBuilder();

        if (confirmedMonth != null && !confirmedMonth.isEmpty()) {
            builder.and(hJDeclarationTaxGSS.colUnnamed.eq(confirmedMonth));
        }
        if (storeCode != null && !storeCode.isEmpty()) {
            builder.and(hJDeclarationTaxGSS.storeCode.eq(storeCode));
        }
        if (startDate != null && !startDate.isEmpty()) {
            builder.and(hJDeclarationTaxGSS.writeDate.goe(startDate));
        }
        if (endDate != null && !endDate.isEmpty()) {
            builder.and(hJDeclarationTaxGSS.writeDate.loe(endDate));
        }
        // 본사/사업단 업로드 구분: 점포코드=0000000000이면 본사, 아니면 사업단
        if ("hq".equals(uploadType)) {
            builder.and(hJDeclarationTaxGSS.storeCode.eq("0000000000"));
        } else if ("bu".equals(uploadType)) {
            builder.and(hJDeclarationTaxGSS.storeCode.ne("0000000000"));
        }

        return queryFactory.selectFrom(hJDeclarationTaxGSS)
                .where(builder)
                .fetch();
    }
}
