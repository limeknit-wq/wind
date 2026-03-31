package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QCollectionInfo is a Querydsl query type for CollectionInfo
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QCollectionInfo extends EntityPathBase<CollectionInfo> {

    private static final long serialVersionUID = 415519616L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QCollectionInfo collectionInfo = new QCollectionInfo("collectionInfo");

    public final StringPath category = createString("category");

    public final StringPath collectionDate = createString("collectionDate");

    public final StringPath collectionEmployeeCode = createString("collectionEmployeeCode");

    public final NumberPath<Integer> collectionNumber = createNumber("collectionNumber", Integer.class);

    public final DateTimePath<java.time.LocalDateTime> collectionRegistrationDate = createDateTime("collectionRegistrationDate", java.time.LocalDateTime.class);

    public final StringPath collectionStatus = createString("collectionStatus");

    public final StringPath contractDate = createString("contractDate");

    public final StringPath contractor = createString("contractor");

    public final DateTimePath<java.time.LocalDateTime> contractTransferDate = createDateTime("contractTransferDate", java.time.LocalDateTime.class);

    public final StringPath contractTransferYn = createString("contractTransferYn");

    public final NumberPath<Integer> elapsedInstallment = createNumber("elapsedInstallment", Integer.class);

    public final StringPath employeeCode = createString("employeeCode");

    public final QInsuranceCompanyCode insuranceCompany;

    public final NumberPath<Long> insurancePremium = createNumber("insurancePremium", Long.class);

    public final StringPath paymentCycle = createString("paymentCycle");

    public final StringPath paymentDate = createString("paymentDate");

    public final NumberPath<Integer> paymentInstallment = createNumber("paymentInstallment", Integer.class);

    public final StringPath paymentMonth = createString("paymentMonth");

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath productName = createString("productName");

    public final NumberPath<Long> seq = createNumber("seq", Long.class);

    public final StringPath transferDate = createString("transferDate");

    public final StringPath userCode = createString("userCode");

    public final StringPath userName = createString("userName");

    public final StringPath worker = createString("worker");

    public QCollectionInfo(String variable) {
        this(CollectionInfo.class, forVariable(variable), INITS);
    }

    public QCollectionInfo(Path<? extends CollectionInfo> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QCollectionInfo(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QCollectionInfo(PathMetadata metadata, PathInits inits) {
        this(CollectionInfo.class, metadata, inits);
    }

    public QCollectionInfo(Class<? extends CollectionInfo> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.insuranceCompany = inits.isInitialized("insuranceCompany") ? new QInsuranceCompanyCode(forProperty("insuranceCompany")) : null;
    }

}

