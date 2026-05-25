package com.appdoggaebi.megaliferootback.common.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.ProductCode;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;

import static com.appdoggaebi.megaliferootback.common.domain.entity.QProductCode.productCode1;

@Repository
public class ProductCodeQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ProductCodeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<ProductCode> search(String partnerCompanyCode, String productName,
                                     String partnerProductCode, boolean recentOnly) {
        BooleanBuilder builder = new BooleanBuilder();

        if (partnerCompanyCode != null && !partnerCompanyCode.isBlank()) {
            builder.and(productCode1.partnerCompanyCode.eq(partnerCompanyCode));
        }
        if (productName != null && !productName.isBlank()) {
            builder.and(productCode1.productName.contains(productName));
        }
        if (partnerProductCode != null && !partnerProductCode.isBlank()) {
            builder.and(productCode1.partnerProductCode.contains(partnerProductCode));
        }
        if (recentOnly) {
            String twoYearsAgo = LocalDate.now().minusYears(2)
                    .format(DateTimeFormatter.ofPattern("yyyyMMdd"));
            builder.and(productCode1.saleStartDate.isNotNull());
            builder.and(productCode1.saleStartDate.goe(twoYearsAgo));
        }

        return queryFactory.selectFrom(productCode1)
                .where(builder)
                .fetch();
    }
}
