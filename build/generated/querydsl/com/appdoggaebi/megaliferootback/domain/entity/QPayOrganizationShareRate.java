package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QPayOrganizationShareRate is a Querydsl query type for PayOrganizationShareRate
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QPayOrganizationShareRate extends EntityPathBase<PayOrganizationShareRate> {

    private static final long serialVersionUID = 2143879096L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QPayOrganizationShareRate payOrganizationShareRate = new QPayOrganizationShareRate("payOrganizationShareRate");

    public final QBranch branch;

    public final StringPath branchCode = createString("branchCode");

    public final StringPath branchName = createString("branchName");

    public final StringPath closingDate = createString("closingDate");

    public final QHeadquarters headquarters;

    public final StringPath headquartersCode = createString("headquartersCode");

    public final StringPath headquartersName = createString("headquartersName");

    public final StringPath managerEmployeeNumber = createString("managerEmployeeNumber");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<java.math.BigDecimal> shareRate = createNumber("shareRate", java.math.BigDecimal.class);

    public final QSubBranch subBranch;

    public final StringPath subBranchCode = createString("subBranchCode");

    public final StringPath subBranchName = createString("subBranchName");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QPayOrganizationShareRate(String variable) {
        this(PayOrganizationShareRate.class, forVariable(variable), INITS);
    }

    public QPayOrganizationShareRate(Path<? extends PayOrganizationShareRate> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QPayOrganizationShareRate(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QPayOrganizationShareRate(PathMetadata metadata, PathInits inits) {
        this(PayOrganizationShareRate.class, metadata, inits);
    }

    public QPayOrganizationShareRate(Class<? extends PayOrganizationShareRate> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branch = inits.isInitialized("branch") ? new QBranch(forProperty("branch")) : null;
        this.headquarters = inits.isInitialized("headquarters") ? new QHeadquarters(forProperty("headquarters")) : null;
        this.subBranch = inits.isInitialized("subBranch") ? new QSubBranch(forProperty("subBranch")) : null;
    }

}

