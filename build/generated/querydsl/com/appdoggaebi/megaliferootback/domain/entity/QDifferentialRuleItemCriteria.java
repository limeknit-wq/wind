package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QDifferentialRuleItemCriteria is a Querydsl query type for DifferentialRuleItemCriteria
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QDifferentialRuleItemCriteria extends EntityPathBase<DifferentialRuleItemCriteria> {

    private static final long serialVersionUID = 2121712221L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QDifferentialRuleItemCriteria differentialRuleItemCriteria = new QDifferentialRuleItemCriteria("differentialRuleItemCriteria");

    public final StringPath applyDate = createString("applyDate");

    public final QBranch branch;

    public final StringPath branchCode = createString("branchCode");

    public final NumberPath<java.math.BigDecimal> evaluationCriteria = createNumber("evaluationCriteria", java.math.BigDecimal.class);

    public final StringPath evaluationItem = createString("evaluationItem");

    public final NumberPath<Integer> evaluationScore = createNumber("evaluationScore", Integer.class);

    public final QHeadquarters headquarters;

    public final StringPath headquartersCode = createString("headquartersCode");

    public final StringPath modifier = createString("modifier");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> seq = createNumber("seq", Long.class);

    public final QSubBranch subBranch;

    public final StringPath subBranchCode = createString("subBranchCode");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath useType = createString("useType");

    public QDifferentialRuleItemCriteria(String variable) {
        this(DifferentialRuleItemCriteria.class, forVariable(variable), INITS);
    }

    public QDifferentialRuleItemCriteria(Path<? extends DifferentialRuleItemCriteria> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QDifferentialRuleItemCriteria(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QDifferentialRuleItemCriteria(PathMetadata metadata, PathInits inits) {
        this(DifferentialRuleItemCriteria.class, metadata, inits);
    }

    public QDifferentialRuleItemCriteria(Class<? extends DifferentialRuleItemCriteria> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branch = inits.isInitialized("branch") ? new QBranch(forProperty("branch")) : null;
        this.headquarters = inits.isInitialized("headquarters") ? new QHeadquarters(forProperty("headquarters")) : null;
        this.subBranch = inits.isInitialized("subBranch") ? new QSubBranch(forProperty("subBranch")) : null;
    }

}

