package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QPerformanceCommissionRule is a Querydsl query type for PerformanceCommissionRule
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QPerformanceCommissionRule extends EntityPathBase<PerformanceCommissionRule> {

    private static final long serialVersionUID = 1045406531L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QPerformanceCommissionRule performanceCommissionRule = new QPerformanceCommissionRule("performanceCommissionRule");

    public final StringPath branch = createString("branch");

    public final QBranch branchEntity;

    public final StringPath commissionName = createString("commissionName");

    public final NumberPath<Integer> commissionRate = createNumber("commissionRate", Integer.class);

    public final StringPath endDate = createString("endDate");

    public final NumberPath<Integer> endSection = createNumber("endSection", Integer.class);

    public final StringPath endType = createString("endType");

    public final StringPath headquarters = createString("headquarters");

    public final QHeadquarters headquartersEntity;

    public final StringPath paymentType = createString("paymentType");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Integer> seq = createNumber("seq", Integer.class);

    public final StringPath startDate = createString("startDate");

    public final NumberPath<Integer> startSection = createNumber("startSection", Integer.class);

    public final StringPath subBranch = createString("subBranch");

    public final QSubBranch subBranchEntity;

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QPerformanceCommissionRule(String variable) {
        this(PerformanceCommissionRule.class, forVariable(variable), INITS);
    }

    public QPerformanceCommissionRule(Path<? extends PerformanceCommissionRule> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QPerformanceCommissionRule(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QPerformanceCommissionRule(PathMetadata metadata, PathInits inits) {
        this(PerformanceCommissionRule.class, metadata, inits);
    }

    public QPerformanceCommissionRule(Class<? extends PerformanceCommissionRule> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branchEntity = inits.isInitialized("branchEntity") ? new QBranch(forProperty("branchEntity")) : null;
        this.headquartersEntity = inits.isInitialized("headquartersEntity") ? new QHeadquarters(forProperty("headquartersEntity")) : null;
        this.subBranchEntity = inits.isInitialized("subBranchEntity") ? new QSubBranch(forProperty("subBranchEntity")) : null;
    }

}

