package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QPayPolicyNumberCommission is a Querydsl query type for PayPolicyNumberCommission
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QPayPolicyNumberCommission extends EntityPathBase<PayPolicyNumberCommission> {

    private static final long serialVersionUID = -1577492070L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QPayPolicyNumberCommission payPolicyNumberCommission = new QPayPolicyNumberCommission("payPolicyNumberCommission");

    public final NumberPath<Long> agentCommission = createNumber("agentCommission", Long.class);

    public final StringPath branchCode = createString("branchCode");

    public final StringPath category = createString("category");

    public final StringPath closingDate = createString("closingDate");

    public final StringPath contractCode = createString("contractCode");

    public final StringPath contractDate = createString("contractDate");

    public final QContractMaster contractMaster;

    public final StringPath contractorName = createString("contractorName");

    public final StringPath contributionReflection = createString("contributionReflection");

    public final NumberPath<Long> convertedInsurancePremium = createNumber("convertedInsurancePremium", Long.class);

    public final StringPath employeeCode = createString("employeeCode");

    public final NumberPath<Long> firstCommission = createNumber("firstCommission", Long.class);

    public final StringPath headquartersCode = createString("headquartersCode");

    public final NumberPath<Long> insurancePremium = createNumber("insurancePremium", Long.class);

    public final StringPath lastPaymentDate = createString("lastPaymentDate");

    public final NumberPath<Long> maintenanceCommission = createNumber("maintenanceCommission", Long.class);

    public final NumberPath<Long> managerCommission = createNumber("managerCommission", Long.class);

    public final StringPath monthStartType = createString("monthStartType");

    public final StringPath organizationName = createString("organizationName");

    public final NumberPath<Long> otherCommission = createNumber("otherCommission", Long.class);

    public final StringPath partnerCompany = createString("partnerCompany");

    public final NumberPath<Integer> paymentInstallment = createNumber("paymentInstallment", Integer.class);

    public final StringPath paymentMethod = createString("paymentMethod");

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath productName = createString("productName");

    public final StringPath productType = createString("productType");

    public final StringPath receivingEmployeeCode = createString("receivingEmployeeCode");

    public final StringPath recruitEmployee = createString("recruitEmployee");

    public final NumberPath<Long> recruiterCommission = createNumber("recruiterCommission", Long.class);

    public final NumberPath<Long> refundCommission = createNumber("refundCommission", Long.class);

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> serialNumber = createNumber("serialNumber", Long.class);

    public final StringPath status = createString("status");

    public final StringPath subBranchCode = createString("subBranchCode");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath teamCode = createString("teamCode");

    public final StringPath vehicleNumber = createString("vehicleNumber");

    public QPayPolicyNumberCommission(String variable) {
        this(PayPolicyNumberCommission.class, forVariable(variable), INITS);
    }

    public QPayPolicyNumberCommission(Path<? extends PayPolicyNumberCommission> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QPayPolicyNumberCommission(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QPayPolicyNumberCommission(PathMetadata metadata, PathInits inits) {
        this(PayPolicyNumberCommission.class, metadata, inits);
    }

    public QPayPolicyNumberCommission(Class<? extends PayPolicyNumberCommission> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.contractMaster = inits.isInitialized("contractMaster") ? new QContractMaster(forProperty("contractMaster"), inits.get("contractMaster")) : null;
    }

}

