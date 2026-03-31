package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QProfitLossAnalysisMiraeAsset is a Querydsl query type for ProfitLossAnalysisMiraeAsset
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QProfitLossAnalysisMiraeAsset extends EntityPathBase<ProfitLossAnalysisMiraeAsset> {

    private static final long serialVersionUID = -1142860275L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QProfitLossAnalysisMiraeAsset profitLossAnalysisMiraeAsset = new QProfitLossAnalysisMiraeAsset("profitLossAnalysisMiraeAsset");

    public final NumberPath<java.math.BigDecimal> bcPaymentRate = createNumber("bcPaymentRate", java.math.BigDecimal.class);

    public final StringPath closingDate = createString("closingDate");

    public final NumberPath<Integer> contractCode = createNumber("contractCode", Integer.class);

    public final NumberPath<Long> contractManagementCommission = createNumber("contractManagementCommission", Long.class);

    public final QContractMaster contractMaster;

    public final StringPath contractType = createString("contractType");

    public final NumberPath<Long> convertedInsurancePremium = createNumber("convertedInsurancePremium", Long.class);

    public final NumberPath<Long> convertedInsurancePremium2ndYear = createNumber("convertedInsurancePremium2ndYear", Long.class);

    public final NumberPath<Long> convertedInsurancePremium3rdYear = createNumber("convertedInsurancePremium3rdYear", Long.class);

    public final StringPath creationDate = createString("creationDate");

    public final NumberPath<Long> efficiencyPerformance = createNumber("efficiencyPerformance", Long.class);

    public final StringPath employeeCode = createString("employeeCode");

    public final NumberPath<Long> expectedPayment = createNumber("expectedPayment", Long.class);

    public final NumberPath<Long> gaManagementCommission = createNumber("gaManagementCommission", Long.class);

    public final NumberPath<Long> initialExpectedPayment = createNumber("initialExpectedPayment", Long.class);

    public final NumberPath<Integer> installment = createNumber("installment", Integer.class);

    public final NumberPath<Integer> installmentPaymentCount = createNumber("installmentPaymentCount", Integer.class);

    public final NumberPath<Integer> maintenanceInstallmentPaymentCount = createNumber("maintenanceInstallmentPaymentCount", Integer.class);

    public final NumberPath<Long> maintenancePerformance = createNumber("maintenancePerformance", Long.class);

    public final NumberPath<Long> paidInsurancePremium = createNumber("paidInsurancePremium", Long.class);

    public final StringPath partnerCompany = createString("partnerCompany");

    public final NumberPath<java.math.BigDecimal> paymentRate = createNumber("paymentRate", java.math.BigDecimal.class);

    public final NumberPath<Long> performanceCommission = createNumber("performanceCommission", Long.class);

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath productCategory = createString("productCategory");

    public final StringPath registrar = createString("registrar");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QProfitLossAnalysisMiraeAsset(String variable) {
        this(ProfitLossAnalysisMiraeAsset.class, forVariable(variable), INITS);
    }

    public QProfitLossAnalysisMiraeAsset(Path<? extends ProfitLossAnalysisMiraeAsset> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QProfitLossAnalysisMiraeAsset(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QProfitLossAnalysisMiraeAsset(PathMetadata metadata, PathInits inits) {
        this(ProfitLossAnalysisMiraeAsset.class, metadata, inits);
    }

    public QProfitLossAnalysisMiraeAsset(Class<? extends ProfitLossAnalysisMiraeAsset> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.contractMaster = inits.isInitialized("contractMaster") ? new QContractMaster(forProperty("contractMaster"), inits.get("contractMaster")) : null;
    }

}

