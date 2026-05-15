package com.appdoggaebi.megaliferootback.commission.repository;

import com.querydsl.core.Tuple;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QRichInsuranceCompanyByPaymentStandard.richInsuranceCompanyByPaymentStandard;

@Repository
public class RichInsuranceCompanyByPaymentStandardQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RichInsuranceCompanyByPaymentStandardQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * distinct 보험사코드+보험사명 조회 (projection — BooleanBuilder 불필요)
     */
    public List<Object[]> findDistinctInsuranceCodeAndName() {
        List<Tuple> tuples = queryFactory
                .select(richInsuranceCompanyByPaymentStandard.insuranceCompanyCode,
                        richInsuranceCompanyByPaymentStandard.insuranceCompanyName)
                .distinct()
                .from(richInsuranceCompanyByPaymentStandard)
                .where(richInsuranceCompanyByPaymentStandard.insuranceCompanyCode.isNotNull(),
                       richInsuranceCompanyByPaymentStandard.insuranceCompanyName.isNotNull())
                .fetch();

        return tuples.stream()
                .map(t -> new Object[]{t.get(0, String.class), t.get(1, String.class)})
                .toList();
    }
}
