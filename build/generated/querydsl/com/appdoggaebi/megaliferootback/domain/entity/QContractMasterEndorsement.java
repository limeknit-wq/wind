package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QContractMasterEndorsement is a Querydsl query type for ContractMasterEndorsement
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QContractMasterEndorsement extends EntityPathBase<ContractMasterEndorsement> {

    private static final long serialVersionUID = -887782938L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QContractMasterEndorsement contractMasterEndorsement = new QContractMasterEndorsement("contractMasterEndorsement");

    public final QContractMaster contractMaster;

    public final NumberPath<Long> differenceConversion = createNumber("differenceConversion", Long.class);

    public final NumberPath<Long> differencePremium = createNumber("differencePremium", Long.class);

    public final StringPath endorsementDate = createString("endorsementDate");

    public final StringPath endorsementType = createString("endorsementType");

    public final StringPath insuranceCompanyCode = createString("insuranceCompanyCode");

    public final NumberPath<Long> modifiedConversion = createNumber("modifiedConversion", Long.class);

    public final NumberPath<Long> modifiedPremium = createNumber("modifiedPremium", Long.class);

    public final StringPath policyNumber = createString("policyNumber");

    public final NumberPath<Long> previousConversion = createNumber("previousConversion", Long.class);

    public final NumberPath<Long> previousPremium = createNumber("previousPremium", Long.class);

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Integer> seq = createNumber("seq", Integer.class);

    public final DateTimePath<java.time.LocalDateTime> workDate = createDateTime("workDate", java.time.LocalDateTime.class);

    public final StringPath worker = createString("worker");

    public QContractMasterEndorsement(String variable) {
        this(ContractMasterEndorsement.class, forVariable(variable), INITS);
    }

    public QContractMasterEndorsement(Path<? extends ContractMasterEndorsement> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QContractMasterEndorsement(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QContractMasterEndorsement(PathMetadata metadata, PathInits inits) {
        this(ContractMasterEndorsement.class, metadata, inits);
    }

    public QContractMasterEndorsement(Class<? extends ContractMasterEndorsement> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.contractMaster = inits.isInitialized("contractMaster") ? new QContractMaster(forProperty("contractMaster"), inits.get("contractMaster")) : null;
    }

}

