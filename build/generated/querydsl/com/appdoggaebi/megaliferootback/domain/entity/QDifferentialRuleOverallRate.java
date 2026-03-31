package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QDifferentialRuleOverallRate is a Querydsl query type for DifferentialRuleOverallRate
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QDifferentialRuleOverallRate extends EntityPathBase<DifferentialRuleOverallRate> {

    private static final long serialVersionUID = -182934878L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QDifferentialRuleOverallRate differentialRuleOverallRate = new QDifferentialRuleOverallRate("differentialRuleOverallRate");

    public final StringPath applyDate = createString("applyDate");

    public final QBranch branch;

    public final StringPath branchCode = createString("branchCode");

    public final StringPath evaluationItem = createString("evaluationItem");

    public final QHeadquarters headquarters;

    public final StringPath headquartersCode = createString("headquartersCode");

    public final NumberPath<Double> itemWeight = createNumber("itemWeight", Double.class);

    public final StringPath modifier = createString("modifier");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> seq = createNumber("seq", Long.class);

    public final QSubBranch subBranch;

    public final StringPath subBranchCode = createString("subBranchCode");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath useType = createString("useType");

    public QDifferentialRuleOverallRate(String variable) {
        this(DifferentialRuleOverallRate.class, forVariable(variable), INITS);
    }

    public QDifferentialRuleOverallRate(Path<? extends DifferentialRuleOverallRate> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QDifferentialRuleOverallRate(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QDifferentialRuleOverallRate(PathMetadata metadata, PathInits inits) {
        this(DifferentialRuleOverallRate.class, metadata, inits);
    }

    public QDifferentialRuleOverallRate(Class<? extends DifferentialRuleOverallRate> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branch = inits.isInitialized("branch") ? new QBranch(forProperty("branch")) : null;
        this.headquarters = inits.isInitialized("headquarters") ? new QHeadquarters(forProperty("headquarters")) : null;
        this.subBranch = inits.isInitialized("subBranch") ? new QSubBranch(forProperty("subBranch")) : null;
    }

}

