package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QOrganizationChangeHistory is a Querydsl query type for OrganizationChangeHistory
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QOrganizationChangeHistory extends EntityPathBase<OrganizationChangeHistory> {

    private static final long serialVersionUID = -1096077123L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QOrganizationChangeHistory organizationChangeHistory = new QOrganizationChangeHistory("organizationChangeHistory");

    public final StringPath branchCode = createString("branchCode");

    public final StringPath changeDate = createString("changeDate");

    public final StringPath changeType = createString("changeType");

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath endDate = createString("endDate");

    public final StringPath headquartersCode = createString("headquartersCode");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> serialNumber = createNumber("serialNumber", Long.class);

    public final StringPath startDate = createString("startDate");

    public final StringPath subBranchCode = createString("subBranchCode");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath teamCode = createString("teamCode");

    public QOrganizationChangeHistory(String variable) {
        this(OrganizationChangeHistory.class, forVariable(variable), INITS);
    }

    public QOrganizationChangeHistory(Path<? extends OrganizationChangeHistory> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QOrganizationChangeHistory(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QOrganizationChangeHistory(PathMetadata metadata, PathInits inits) {
        this(OrganizationChangeHistory.class, metadata, inits);
    }

    public QOrganizationChangeHistory(Class<? extends OrganizationChangeHistory> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
    }

}

