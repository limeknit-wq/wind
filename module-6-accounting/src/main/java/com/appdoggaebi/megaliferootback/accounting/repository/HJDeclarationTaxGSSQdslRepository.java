package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationTaxGSS;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    public List<HJDeclarationTaxGSS> search(String confirmedMonth, String storeCode,
                                              String startDate, String endDate, String uploadType) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkConfirmedMonth(confirmedMonth))
                .and(checkStoreCode(storeCode))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkUploadType(uploadType));
        return queryFactory.selectFrom(hJDeclarationTaxGSS)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkConfirmedMonth(String confirmedMonth) {
        return (confirmedMonth != null && !confirmedMonth.isEmpty()) ? hJDeclarationTaxGSS.colUnnamed.eq(confirmedMonth) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? hJDeclarationTaxGSS.storeCode.eq(storeCode) : null;
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty()) ? hJDeclarationTaxGSS.writeDate.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty()) ? hJDeclarationTaxGSS.writeDate.loe(endDate) : null;
    }

    private BooleanExpression checkUploadType(String uploadType) {
        if ("hq".equals(uploadType)) {
            return hJDeclarationTaxGSS.storeCode.eq("0000000000");
        } else if ("bu".equals(uploadType)) {
            return hJDeclarationTaxGSS.storeCode.ne("0000000000");
        }
        return null;
    }
}
