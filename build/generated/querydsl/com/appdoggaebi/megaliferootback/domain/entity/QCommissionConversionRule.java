package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QCommissionConversionRule is a Querydsl query type for CommissionConversionRule
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCommissionConversionRule extends EntityPathBase<CommissionConversionRule> {

    private static final long serialVersionUID = 1318201617L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QCommissionConversionRule commissionConversionRule = new QCommissionConversionRule("commissionConversionRule");

    public final NumberPath<Integer> adjustmentRate = createNumber("adjustmentRate", Integer.class);

    public final QBranch branch;

    public final StringPath endDate = createString("endDate");

    public final StringPath endType = createString("endType");

    public final QHeadquarters headquarters;

    public final StringPath insuranceCompanyCode = createString("insuranceCompanyCode");

    public final StringPath insuranceCompanyType = createString("insuranceCompanyType");

    public final StringPath paymentCriteria = createString("paymentCriteria");

    public final StringPath paymentCycle = createString("paymentCycle");

    public final NumberPath<Integer> paymentEnd = createNumber("paymentEnd", Integer.class);

    public final NumberPath<Integer> paymentStart = createNumber("paymentStart", Integer.class);

    public final NumberPath<Long> premiumEnd = createNumber("premiumEnd", Long.class);

    public final NumberPath<Long> premiumStart = createNumber("premiumStart", Long.class);

    public final StringPath productCode = createString("productCode");

    public final StringPath productName = createString("productName");

    public final StringPath productType = createString("productType");

    public final StringPath registrar = createString("registrar");

    public final NumberPath<Integer> seq = createNumber("seq", Integer.class);

    public final StringPath startDate = createString("startDate");

    public final QSubBranch subBranch;

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QCommissionConversionRule(String variable) {
        this(CommissionConversionRule.class, forVariable(variable), INITS);
    }

    public QCommissionConversionRule(Path<? extends CommissionConversionRule> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QCommissionConversionRule(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QCommissionConversionRule(PathMetadata metadata, PathInits inits) {
        this(CommissionConversionRule.class, metadata, inits);
    }

    public QCommissionConversionRule(Class<? extends CommissionConversionRule> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branch = inits.isInitialized("branch") ? new QBranch(forProperty("branch")) : null;
        this.headquarters = inits.isInitialized("headquarters") ? new QHeadquarters(forProperty("headquarters")) : null;
        this.subBranch = inits.isInitialized("subBranch") ? new QSubBranch(forProperty("subBranch")) : null;
    }

}

