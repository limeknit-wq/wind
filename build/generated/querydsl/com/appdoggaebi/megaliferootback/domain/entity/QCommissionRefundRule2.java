package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QCommissionRefundRule2 is a Querydsl query type for CommissionRefundRule2
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCommissionRefundRule2 extends EntityPathBase<CommissionRefundRule2> {

    private static final long serialVersionUID = 1208857759L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QCommissionRefundRule2 commissionRefundRule2 = new QCommissionRefundRule2("commissionRefundRule2");

    public final StringPath branch = createString("branch");

    public final QBranch branchEntity;

    public final StringPath endDate = createString("endDate");

    public final StringPath endType = createString("endType");

    public final StringPath headquarters = createString("headquarters");

    public final QHeadquarters headquartersEntity;

    public final StringPath insuranceCompanyCode = createString("insuranceCompanyCode");

    public final QInsuranceCompanyCode insuranceCompanyCodeEntity;

    public final StringPath insuranceCompanyType = createString("insuranceCompanyType");

    public final StringPath paymentType = createString("paymentType");

    public final StringPath position = createString("position");

    public final StringPath productType = createString("productType");

    public final NumberPath<Integer> refundRate10 = createNumber("refundRate10", Integer.class);

    public final NumberPath<Integer> refundRate11 = createNumber("refundRate11", Integer.class);

    public final NumberPath<Integer> refundRate12 = createNumber("refundRate12", Integer.class);

    public final NumberPath<Integer> refundRate13 = createNumber("refundRate13", Integer.class);

    public final NumberPath<Integer> refundRate14 = createNumber("refundRate14", Integer.class);

    public final NumberPath<Integer> refundRate15 = createNumber("refundRate15", Integer.class);

    public final NumberPath<Integer> refundRate16 = createNumber("refundRate16", Integer.class);

    public final NumberPath<Integer> refundRate17 = createNumber("refundRate17", Integer.class);

    public final NumberPath<Integer> refundRate18 = createNumber("refundRate18", Integer.class);

    public final NumberPath<Integer> refundRate19 = createNumber("refundRate19", Integer.class);

    public final NumberPath<Integer> refundRate2 = createNumber("refundRate2", Integer.class);

    public final NumberPath<Integer> refundRate20 = createNumber("refundRate20", Integer.class);

    public final NumberPath<Integer> refundRate21 = createNumber("refundRate21", Integer.class);

    public final NumberPath<Integer> refundRate22 = createNumber("refundRate22", Integer.class);

    public final NumberPath<Integer> refundRate23 = createNumber("refundRate23", Integer.class);

    public final NumberPath<Integer> refundRate24 = createNumber("refundRate24", Integer.class);

    public final NumberPath<Integer> refundRate3 = createNumber("refundRate3", Integer.class);

    public final NumberPath<Integer> refundRate4 = createNumber("refundRate4", Integer.class);

    public final NumberPath<Integer> refundRate5 = createNumber("refundRate5", Integer.class);

    public final NumberPath<Integer> refundRate6 = createNumber("refundRate6", Integer.class);

    public final NumberPath<Integer> refundRate7 = createNumber("refundRate7", Integer.class);

    public final NumberPath<Integer> refundRate8 = createNumber("refundRate8", Integer.class);

    public final NumberPath<Integer> refundRate9 = createNumber("refundRate9", Integer.class);

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Integer> seq = createNumber("seq", Integer.class);

    public final StringPath startDate = createString("startDate");

    public final StringPath subBranch = createString("subBranch");

    public final QSubBranch subBranchEntity;

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QCommissionRefundRule2(String variable) {
        this(CommissionRefundRule2.class, forVariable(variable), INITS);
    }

    public QCommissionRefundRule2(Path<? extends CommissionRefundRule2> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QCommissionRefundRule2(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QCommissionRefundRule2(PathMetadata metadata, PathInits inits) {
        this(CommissionRefundRule2.class, metadata, inits);
    }

    public QCommissionRefundRule2(Class<? extends CommissionRefundRule2> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branchEntity = inits.isInitialized("branchEntity") ? new QBranch(forProperty("branchEntity")) : null;
        this.headquartersEntity = inits.isInitialized("headquartersEntity") ? new QHeadquarters(forProperty("headquartersEntity")) : null;
        this.insuranceCompanyCodeEntity = inits.isInitialized("insuranceCompanyCodeEntity") ? new QInsuranceCompanyCode(forProperty("insuranceCompanyCodeEntity")) : null;
        this.subBranchEntity = inits.isInitialized("subBranchEntity") ? new QSubBranch(forProperty("subBranchEntity")) : null;
    }

}

