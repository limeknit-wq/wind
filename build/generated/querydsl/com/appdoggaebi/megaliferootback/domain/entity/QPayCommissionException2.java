package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QPayCommissionException2 is a Querydsl query type for PayCommissionException2
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QPayCommissionException2 extends EntityPathBase<PayCommissionException2> {

    private static final long serialVersionUID = 2055443778L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QPayCommissionException2 payCommissionException2 = new QPayCommissionException2("payCommissionException2");

    public final StringPath branchCode = createString("branchCode");

    public final StringPath branchManagerCode = createString("branchManagerCode");

    public final StringPath closingDate = createString("closingDate");

    public final StringPath collectionEmployee = createString("collectionEmployee");

    public final StringPath contributionReflectionYn = createString("contributionReflectionYn");

    public final NumberPath<Long> deductionAmount = createNumber("deductionAmount", Long.class);

    public final StringPath directReflectionYn = createString("directReflectionYn");

    public final StringPath excelRegistrationYn = createString("excelRegistrationYn");

    public final StringPath exceptionType = createString("exceptionType");

    public final StringPath headquartersCode = createString("headquartersCode");

    public final QInsuranceCompanyCode insuranceCompany;

    public final StringPath insuranceCompanyCode = createString("insuranceCompanyCode");

    public final StringPath insuranceCompanyName = createString("insuranceCompanyName");

    public final DateTimePath<java.time.LocalDateTime> modifyDate = createDateTime("modifyDate", java.time.LocalDateTime.class);

    public final NumberPath<Long> paymentAmount = createNumber("paymentAmount", Long.class);

    public final StringPath paymentDeductionItem = createString("paymentDeductionItem");

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath policyYn = createString("policyYn");

    public final StringPath previousPaymentDeductionYn = createString("previousPaymentDeductionYn");

    public final StringPath registerEmployeeCode = createString("registerEmployeeCode");

    public final DateTimePath<java.time.LocalDateTime> registrationDate = createDateTime("registrationDate", java.time.LocalDateTime.class);

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> serialNumber = createNumber("serialNumber", Long.class);

    public final StringPath subBranchCode = createString("subBranchCode");

    public final StringPath taxBaseYn = createString("taxBaseYn");

    public final StringPath teamCode = createString("teamCode");

    public final StringPath withholdingTaxDeductionYn = createString("withholdingTaxDeductionYn");

    public QPayCommissionException2(String variable) {
        this(PayCommissionException2.class, forVariable(variable), INITS);
    }

    public QPayCommissionException2(Path<? extends PayCommissionException2> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QPayCommissionException2(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QPayCommissionException2(PathMetadata metadata, PathInits inits) {
        this(PayCommissionException2.class, metadata, inits);
    }

    public QPayCommissionException2(Class<? extends PayCommissionException2> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.insuranceCompany = inits.isInitialized("insuranceCompany") ? new QInsuranceCompanyCode(forProperty("insuranceCompany")) : null;
    }

}

