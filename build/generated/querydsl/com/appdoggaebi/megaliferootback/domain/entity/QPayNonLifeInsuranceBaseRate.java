package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QPayNonLifeInsuranceBaseRate is a Querydsl query type for PayNonLifeInsuranceBaseRate
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QPayNonLifeInsuranceBaseRate extends EntityPathBase<PayNonLifeInsuranceBaseRate> {

    private static final long serialVersionUID = 923957782L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QPayNonLifeInsuranceBaseRate payNonLifeInsuranceBaseRate = new QPayNonLifeInsuranceBaseRate("payNonLifeInsuranceBaseRate");

    public final NumberPath<java.math.BigDecimal> basePerformance = createNumber("basePerformance", java.math.BigDecimal.class);

    public final StringPath categoryCode = createString("categoryCode");

    public final StringPath closingDate = createString("closingDate");

    public final StringPath commissionName = createString("commissionName");

    public final QInsuranceCompanyCode insuranceCompany;

    public final StringPath partnerCompany = createString("partnerCompany");

    public QPayNonLifeInsuranceBaseRate(String variable) {
        this(PayNonLifeInsuranceBaseRate.class, forVariable(variable), INITS);
    }

    public QPayNonLifeInsuranceBaseRate(Path<? extends PayNonLifeInsuranceBaseRate> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QPayNonLifeInsuranceBaseRate(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QPayNonLifeInsuranceBaseRate(PathMetadata metadata, PathInits inits) {
        this(PayNonLifeInsuranceBaseRate.class, metadata, inits);
    }

    public QPayNonLifeInsuranceBaseRate(Class<? extends PayNonLifeInsuranceBaseRate> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.insuranceCompany = inits.isInitialized("insuranceCompany") ? new QInsuranceCompanyCode(forProperty("insuranceCompany")) : null;
    }

}

