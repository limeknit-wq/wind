package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QDifferentialRuleFinalPayRate is a Querydsl query type for DifferentialRuleFinalPayRate
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QDifferentialRuleFinalPayRate extends EntityPathBase<DifferentialRuleFinalPayRate> {

    private static final long serialVersionUID = 872483357L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QDifferentialRuleFinalPayRate differentialRuleFinalPayRate = new QDifferentialRuleFinalPayRate("differentialRuleFinalPayRate");

    public final StringPath applyDate = createString("applyDate");

    public final QBranch branch;

    public final StringPath branchCode = createString("branchCode");

    public final NumberPath<Integer> finalEvaluationScore = createNumber("finalEvaluationScore", Integer.class);

    public final QHeadquarters headquarters;

    public final StringPath headquartersCode = createString("headquartersCode");

    public final StringPath paymentCriteria = createString("paymentCriteria");

    public final NumberPath<Integer> paymentRate = createNumber("paymentRate", Integer.class);

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> seq = createNumber("seq", Long.class);

    public final QSubBranch subBranch;

    public final StringPath subBranchCode = createString("subBranchCode");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath useType = createString("useType");

    public QDifferentialRuleFinalPayRate(String variable) {
        this(DifferentialRuleFinalPayRate.class, forVariable(variable), INITS);
    }

    public QDifferentialRuleFinalPayRate(Path<? extends DifferentialRuleFinalPayRate> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QDifferentialRuleFinalPayRate(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QDifferentialRuleFinalPayRate(PathMetadata metadata, PathInits inits) {
        this(DifferentialRuleFinalPayRate.class, metadata, inits);
    }

    public QDifferentialRuleFinalPayRate(Class<? extends DifferentialRuleFinalPayRate> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branch = inits.isInitialized("branch") ? new QBranch(forProperty("branch")) : null;
        this.headquarters = inits.isInitialized("headquarters") ? new QHeadquarters(forProperty("headquarters")) : null;
        this.subBranch = inits.isInitialized("subBranch") ? new QSubBranch(forProperty("subBranch")) : null;
    }

}

