package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QCommissionAccumulation is a Querydsl query type for CommissionAccumulation
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCommissionAccumulation extends EntityPathBase<CommissionAccumulation> {

    private static final long serialVersionUID = 1994903908L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QCommissionAccumulation commissionAccumulation = new QCommissionAccumulation("commissionAccumulation");

    public final StringPath accumulationDate = createString("accumulationDate");

    public final NumberPath<Integer> accumulationTargetAmount = createNumber("accumulationTargetAmount", Integer.class);

    public final StringPath accumulationType = createString("accumulationType");

    public final NumberPath<Integer> amount = createNumber("amount", Integer.class);

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final NumberPath<Integer> preTaxTotalPayment = createNumber("preTaxTotalPayment", Integer.class);

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final StringPath rePaymentDate = createString("rePaymentDate");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QCommissionAccumulation(String variable) {
        this(CommissionAccumulation.class, forVariable(variable), INITS);
    }

    public QCommissionAccumulation(Path<? extends CommissionAccumulation> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QCommissionAccumulation(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QCommissionAccumulation(PathMetadata metadata, PathInits inits) {
        this(CommissionAccumulation.class, metadata, inits);
    }

    public QCommissionAccumulation(Class<? extends CommissionAccumulation> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
    }

}

