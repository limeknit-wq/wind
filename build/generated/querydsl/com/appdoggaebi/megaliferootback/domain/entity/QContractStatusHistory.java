package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QContractStatusHistory is a Querydsl query type for ContractStatusHistory
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QContractStatusHistory extends EntityPathBase<ContractStatusHistory> {

    private static final long serialVersionUID = -1204618564L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QContractStatusHistory contractStatusHistory = new QContractStatusHistory("contractStatusHistory");

    public final StringPath changeType = createString("changeType");

    public final QContractMaster contractMaster;

    public final StringPath contractStatus = createString("contractStatus");

    public final StringPath endDate = createString("endDate");

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> serialNumber = createNumber("serialNumber", Long.class);

    public final StringPath startDate = createString("startDate");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QContractStatusHistory(String variable) {
        this(ContractStatusHistory.class, forVariable(variable), INITS);
    }

    public QContractStatusHistory(Path<? extends ContractStatusHistory> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QContractStatusHistory(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QContractStatusHistory(PathMetadata metadata, PathInits inits) {
        this(ContractStatusHistory.class, metadata, inits);
    }

    public QContractStatusHistory(Class<? extends ContractStatusHistory> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.contractMaster = inits.isInitialized("contractMaster") ? new QContractMaster(forProperty("contractMaster"), inits.get("contractMaster")) : null;
    }

}

