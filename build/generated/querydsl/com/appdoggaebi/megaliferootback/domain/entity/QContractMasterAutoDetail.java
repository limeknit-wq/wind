package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QContractMasterAutoDetail is a Querydsl query type for ContractMasterAutoDetail
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QContractMasterAutoDetail extends EntityPathBase<ContractMasterAutoDetail> {

    private static final long serialVersionUID = -1410725336L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QContractMasterAutoDetail contractMasterAutoDetail = new QContractMasterAutoDetail("contractMasterAutoDetail");

    public final NumberPath<Integer> contractCode = createNumber("contractCode", Integer.class);

    public final QContractMaster contractMaster;

    public final StringPath contractRoute = createString("contractRoute");

    public final NumberPath<Long> firstPremium = createNumber("firstPremium", Long.class);

    public final StringPath grade = createString("grade");

    public final StringPath insuranceType1 = createString("insuranceType1");

    public final StringPath insuranceType2 = createString("insuranceType2");

    public final StringPath nextInstallmentDate = createString("nextInstallmentDate");

    public final NumberPath<Long> nextPremium = createNumber("nextPremium", Long.class);

    public final StringPath partnerCompany = createString("partnerCompany");

    public final StringPath paymentDueDate = createString("paymentDueDate");

    public final StringPath paymentInstallment = createString("paymentInstallment");

    public final StringPath paymentMethod = createString("paymentMethod");

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Integer> renewalContractCode = createNumber("renewalContractCode", Integer.class);

    public final StringPath specialClause1 = createString("specialClause1");

    public final StringPath specialClause2 = createString("specialClause2");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath vehicleName = createString("vehicleName");

    public final StringPath vehicleNumber = createString("vehicleNumber");

    public final StringPath vehicleType = createString("vehicleType");

    public final StringPath vehicleUsage = createString("vehicleUsage");

    public final NumberPath<Long> vehicleValue = createNumber("vehicleValue", Long.class);

    public final StringPath vehicleYear = createString("vehicleYear");

    public QContractMasterAutoDetail(String variable) {
        this(ContractMasterAutoDetail.class, forVariable(variable), INITS);
    }

    public QContractMasterAutoDetail(Path<? extends ContractMasterAutoDetail> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QContractMasterAutoDetail(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QContractMasterAutoDetail(PathMetadata metadata, PathInits inits) {
        this(ContractMasterAutoDetail.class, metadata, inits);
    }

    public QContractMasterAutoDetail(Class<? extends ContractMasterAutoDetail> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.contractMaster = inits.isInitialized("contractMaster") ? new QContractMaster(forProperty("contractMaster"), inits.get("contractMaster")) : null;
    }

}

