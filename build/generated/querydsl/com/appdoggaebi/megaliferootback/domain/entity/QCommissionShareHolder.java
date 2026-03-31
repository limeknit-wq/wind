package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QCommissionShareHolder is a Querydsl query type for CommissionShareHolder
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCommissionShareHolder extends EntityPathBase<CommissionShareHolder> {

    private static final long serialVersionUID = -1836468500L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QCommissionShareHolder commissionShareHolder = new QCommissionShareHolder("commissionShareHolder");

    public final NumberPath<Integer> contractCode = createNumber("contractCode", Integer.class);

    public final QContractMaster contractMaster;

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final StringPath shareRate = createString("shareRate");

    public final StringPath shareType = createString("shareType");

    public final StringPath systemDate = createString("systemDate");

    public QCommissionShareHolder(String variable) {
        this(CommissionShareHolder.class, forVariable(variable), INITS);
    }

    public QCommissionShareHolder(Path<? extends CommissionShareHolder> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QCommissionShareHolder(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QCommissionShareHolder(PathMetadata metadata, PathInits inits) {
        this(CommissionShareHolder.class, metadata, inits);
    }

    public QCommissionShareHolder(Class<? extends CommissionShareHolder> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.contractMaster = inits.isInitialized("contractMaster") ? new QContractMaster(forProperty("contractMaster"), inits.get("contractMaster")) : null;
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
    }

}

