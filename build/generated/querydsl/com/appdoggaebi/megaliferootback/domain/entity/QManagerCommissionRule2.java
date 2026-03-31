package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QManagerCommissionRule2 is a Querydsl query type for ManagerCommissionRule2
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QManagerCommissionRule2 extends EntityPathBase<ManagerCommissionRule2> {

    private static final long serialVersionUID = 1140057650L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QManagerCommissionRule2 managerCommissionRule2 = new QManagerCommissionRule2("managerCommissionRule2");

    public final StringPath branch = createString("branch");

    public final QBranch branchEntity;

    public final StringPath category = createString("category");

    public final StringPath commissionName = createString("commissionName");

    public final NumberPath<Integer> commissionRate = createNumber("commissionRate", Integer.class);

    public final StringPath endDate = createString("endDate");

    public final NumberPath<Integer> endSection = createNumber("endSection", Integer.class);

    public final StringPath endType = createString("endType");

    public final StringPath headquarters = createString("headquarters");

    public final QHeadquarters headquartersEntity;

    public final NumberPath<Integer> joinEnd = createNumber("joinEnd", Integer.class);

    public final NumberPath<Integer> joinStart = createNumber("joinStart", Integer.class);

    public final StringPath lifeNonLifeType = createString("lifeNonLifeType");

    public final StringPath paymentType = createString("paymentType");

    public final NumberPath<Integer> personnelEnd = createNumber("personnelEnd", Integer.class);

    public final NumberPath<Integer> personnelStart = createNumber("personnelStart", Integer.class);

    public final StringPath positionCode = createString("positionCode");

    public final QPositionCode positionCodeEntity;

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Integer> seq = createNumber("seq", Integer.class);

    public final StringPath startDate = createString("startDate");

    public final NumberPath<Integer> startSection = createNumber("startSection", Integer.class);

    public final StringPath subBranch = createString("subBranch");

    public final QSubBranch subBranchEntity;

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QManagerCommissionRule2(String variable) {
        this(ManagerCommissionRule2.class, forVariable(variable), INITS);
    }

    public QManagerCommissionRule2(Path<? extends ManagerCommissionRule2> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QManagerCommissionRule2(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QManagerCommissionRule2(PathMetadata metadata, PathInits inits) {
        this(ManagerCommissionRule2.class, metadata, inits);
    }

    public QManagerCommissionRule2(Class<? extends ManagerCommissionRule2> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branchEntity = inits.isInitialized("branchEntity") ? new QBranch(forProperty("branchEntity")) : null;
        this.headquartersEntity = inits.isInitialized("headquartersEntity") ? new QHeadquarters(forProperty("headquartersEntity")) : null;
        this.positionCodeEntity = inits.isInitialized("positionCodeEntity") ? new QPositionCode(forProperty("positionCodeEntity")) : null;
        this.subBranchEntity = inits.isInitialized("subBranchEntity") ? new QSubBranch(forProperty("subBranchEntity")) : null;
    }

}

