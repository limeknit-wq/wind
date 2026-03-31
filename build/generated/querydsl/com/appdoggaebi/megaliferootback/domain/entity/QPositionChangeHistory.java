package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QPositionChangeHistory is a Querydsl query type for PositionChangeHistory
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QPositionChangeHistory extends EntityPathBase<PositionChangeHistory> {

    private static final long serialVersionUID = -1095484793L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QPositionChangeHistory positionChangeHistory = new QPositionChangeHistory("positionChangeHistory");

    public final StringPath changeType = createString("changeType");

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath employmentType = createString("employmentType");

    public final StringPath endDate = createString("endDate");

    public final StringPath positionCode = createString("positionCode");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> serialNumber = createNumber("serialNumber", Long.class);

    public final StringPath startDate = createString("startDate");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QPositionChangeHistory(String variable) {
        this(PositionChangeHistory.class, forVariable(variable), INITS);
    }

    public QPositionChangeHistory(Path<? extends PositionChangeHistory> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QPositionChangeHistory(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QPositionChangeHistory(PathMetadata metadata, PathInits inits) {
        this(PositionChangeHistory.class, metadata, inits);
    }

    public QPositionChangeHistory(Class<? extends PositionChangeHistory> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
    }

}

