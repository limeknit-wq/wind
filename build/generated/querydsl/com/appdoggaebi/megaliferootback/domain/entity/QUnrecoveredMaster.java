package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QUnrecoveredMaster is a Querydsl query type for UnrecoveredMaster
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QUnrecoveredMaster extends EntityPathBase<UnrecoveredMaster> {

    private static final long serialVersionUID = 682504696L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QUnrecoveredMaster unrecoveredMaster = new QUnrecoveredMaster("unrecoveredMaster");

    public final NumberPath<Long> currentDayAmount = createNumber("currentDayAmount", Long.class);

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final NumberPath<Long> previousDayAmount = createNumber("previousDayAmount", Long.class);

    public final NumberPath<Long> recoveryAmount = createNumber("recoveryAmount", Long.class);

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath unrecoveredDate = createString("unrecoveredDate");

    public QUnrecoveredMaster(String variable) {
        this(UnrecoveredMaster.class, forVariable(variable), INITS);
    }

    public QUnrecoveredMaster(Path<? extends UnrecoveredMaster> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QUnrecoveredMaster(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QUnrecoveredMaster(PathMetadata metadata, PathInits inits) {
        this(UnrecoveredMaster.class, metadata, inits);
    }

    public QUnrecoveredMaster(Class<? extends UnrecoveredMaster> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
    }

}

