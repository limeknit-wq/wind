package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QManagerCommissionRule is a Querydsl query type for ManagerCommissionRule
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QManagerCommissionRule extends EntityPathBase<ManagerCommissionRule> {

    private static final long serialVersionUID = 452418048L;

    public static final QManagerCommissionRule managerCommissionRule = new QManagerCommissionRule("managerCommissionRule");

    public final StringPath branch = createString("branch");

    public final StringPath category = createString("category");

    public final StringPath commissionName = createString("commissionName");

    public final NumberPath<Integer> commissionRate = createNumber("commissionRate", Integer.class);

    public final StringPath endDate = createString("endDate");

    public final NumberPath<Integer> endSection = createNumber("endSection", Integer.class);

    public final StringPath endType = createString("endType");

    public final StringPath headquarters = createString("headquarters");

    public final NumberPath<Integer> joinEnd = createNumber("joinEnd", Integer.class);

    public final NumberPath<Integer> joinStart = createNumber("joinStart", Integer.class);

    public final StringPath lifeNonLifeType = createString("lifeNonLifeType");

    public final StringPath paymentType = createString("paymentType");

    public final NumberPath<Integer> personnelEnd = createNumber("personnelEnd", Integer.class);

    public final NumberPath<Integer> personnelStart = createNumber("personnelStart", Integer.class);

    public final StringPath positionCode = createString("positionCode");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Integer> seq = createNumber("seq", Integer.class);

    public final StringPath startDate = createString("startDate");

    public final NumberPath<Integer> startSection = createNumber("startSection", Integer.class);

    public final StringPath subBranch = createString("subBranch");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QManagerCommissionRule(String variable) {
        super(ManagerCommissionRule.class, forVariable(variable));
    }

    public QManagerCommissionRule(Path<? extends ManagerCommissionRule> path) {
        super(path.getType(), path.getMetadata());
    }

    public QManagerCommissionRule(PathMetadata metadata) {
        super(ManagerCommissionRule.class, metadata);
    }

}

