package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QCollectionNumberManagement is a Querydsl query type for CollectionNumberManagement
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCollectionNumberManagement extends EntityPathBase<CollectionNumberManagement> {

    private static final long serialVersionUID = 521907262L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QCollectionNumberManagement collectionNumberManagement = new QCollectionNumberManagement("collectionNumberManagement");

    public final QBranch branch;

    public final StringPath closingDate = createString("closingDate");

    public final QEmployee employee;

    public final StringPath employeeName = createString("employeeName");

    public final QHeadquarters headquarters;

    public final QInsuranceCompanyCode insuranceCompany;

    public final StringPath insuranceCompanyCode = createString("insuranceCompanyCode");

    public final StringPath linkedEmployeeNumber = createString("linkedEmployeeNumber");

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final QSubBranch subBranch;

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QCollectionNumberManagement(String variable) {
        this(CollectionNumberManagement.class, forVariable(variable), INITS);
    }

    public QCollectionNumberManagement(Path<? extends CollectionNumberManagement> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QCollectionNumberManagement(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QCollectionNumberManagement(PathMetadata metadata, PathInits inits) {
        this(CollectionNumberManagement.class, metadata, inits);
    }

    public QCollectionNumberManagement(Class<? extends CollectionNumberManagement> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branch = inits.isInitialized("branch") ? new QBranch(forProperty("branch")) : null;
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
        this.headquarters = inits.isInitialized("headquarters") ? new QHeadquarters(forProperty("headquarters")) : null;
        this.insuranceCompany = inits.isInitialized("insuranceCompany") ? new QInsuranceCompanyCode(forProperty("insuranceCompany")) : null;
        this.subBranch = inits.isInitialized("subBranch") ? new QSubBranch(forProperty("subBranch")) : null;
    }

}

