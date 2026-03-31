package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QOrganizationMaster is a Querydsl query type for OrganizationMaster
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QOrganizationMaster extends EntityPathBase<OrganizationMaster> {

    private static final long serialVersionUID = -1020546423L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QOrganizationMaster organizationMaster = new QOrganizationMaster("organizationMaster");

    public final QBranch branch;

    public final StringPath branchCode = createString("branchCode");

    public final StringPath endDate = createString("endDate");

    public final QHeadquarters headquarters;

    public final StringPath headquartersCode = createString("headquartersCode");

    public final StringPath organizationName = createString("organizationName");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> serialNumber = createNumber("serialNumber", Long.class);

    public final StringPath startDate = createString("startDate");

    public final QSubBranch subBranch;

    public final StringPath subBranchCode = createString("subBranchCode");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final QTeam team;

    public final StringPath teamCode = createString("teamCode");

    public QOrganizationMaster(String variable) {
        this(OrganizationMaster.class, forVariable(variable), INITS);
    }

    public QOrganizationMaster(Path<? extends OrganizationMaster> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QOrganizationMaster(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QOrganizationMaster(PathMetadata metadata, PathInits inits) {
        this(OrganizationMaster.class, metadata, inits);
    }

    public QOrganizationMaster(Class<? extends OrganizationMaster> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branch = inits.isInitialized("branch") ? new QBranch(forProperty("branch")) : null;
        this.headquarters = inits.isInitialized("headquarters") ? new QHeadquarters(forProperty("headquarters")) : null;
        this.subBranch = inits.isInitialized("subBranch") ? new QSubBranch(forProperty("subBranch")) : null;
        this.team = inits.isInitialized("team") ? new QTeam(forProperty("team")) : null;
    }

}

