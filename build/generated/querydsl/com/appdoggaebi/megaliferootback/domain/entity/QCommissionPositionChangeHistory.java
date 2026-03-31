package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QCommissionPositionChangeHistory is a Querydsl query type for CommissionPositionChangeHistory
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCommissionPositionChangeHistory extends EntityPathBase<CommissionPositionChangeHistory> {

    private static final long serialVersionUID = -1919695012L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QCommissionPositionChangeHistory commissionPositionChangeHistory = new QCommissionPositionChangeHistory("commissionPositionChangeHistory");

    public final StringPath changeType = createString("changeType");

    public final QCommissionPositionCode commissionPositionCode;

    public final QEmployee employee;

    public final StringPath endDate = createString("endDate");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> serialNumber = createNumber("serialNumber", Long.class);

    public final StringPath startDate = createString("startDate");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QCommissionPositionChangeHistory(String variable) {
        this(CommissionPositionChangeHistory.class, forVariable(variable), INITS);
    }

    public QCommissionPositionChangeHistory(Path<? extends CommissionPositionChangeHistory> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QCommissionPositionChangeHistory(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QCommissionPositionChangeHistory(PathMetadata metadata, PathInits inits) {
        this(CommissionPositionChangeHistory.class, metadata, inits);
    }

    public QCommissionPositionChangeHistory(Class<? extends CommissionPositionChangeHistory> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.commissionPositionCode = inits.isInitialized("commissionPositionCode") ? new QCommissionPositionCode(forProperty("commissionPositionCode")) : null;
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
    }

}

