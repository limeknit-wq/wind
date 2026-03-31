package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QProfitLossAnalysisPaidCommission is a Querydsl query type for ProfitLossAnalysisPaidCommission
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QProfitLossAnalysisPaidCommission extends EntityPathBase<ProfitLossAnalysisPaidCommission> {

    private static final long serialVersionUID = -674783922L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QProfitLossAnalysisPaidCommission profitLossAnalysisPaidCommission = new QProfitLossAnalysisPaidCommission("profitLossAnalysisPaidCommission");

    public final NumberPath<Long> actualIncomeCommissionAmount = createNumber("actualIncomeCommissionAmount", Long.class);

    public final NumberPath<java.math.BigDecimal> bcPaymentRate = createNumber("bcPaymentRate", java.math.BigDecimal.class);

    public final QCommissionPositionCode commissionPositionCode;

    public final NumberPath<Integer> commissionPositionCodeValue = createNumber("commissionPositionCodeValue", Integer.class);

    public final NumberPath<Integer> contractCode = createNumber("contractCode", Integer.class);

    public final QContractMaster contractMaster;

    public final NumberPath<Long> convertedInsurancePremium = createNumber("convertedInsurancePremium", Long.class);

    public final NumberPath<Long> convertedInsurancePremium2ndYear = createNumber("convertedInsurancePremium2ndYear", Long.class);

    public final NumberPath<Long> convertedInsurancePremium3rdYear = createNumber("convertedInsurancePremium3rdYear", Long.class);

    public final StringPath creationDate = createString("creationDate");

    public final NumberPath<Long> divisionManagerOv = createNumber("divisionManagerOv", Long.class);

    public final NumberPath<Long> efficiencyPerformance = createNumber("efficiencyPerformance", Long.class);

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath exceptionType = createString("exceptionType");

    public final NumberPath<Long> expectedPayment = createNumber("expectedPayment", Long.class);

    public final NumberPath<Long> gaAdjustedPerformance = createNumber("gaAdjustedPerformance", Long.class);

    public final NumberPath<java.math.BigDecimal> gaAdjustmentRate = createNumber("gaAdjustmentRate", java.math.BigDecimal.class);

    public final NumberPath<Long> initialExpectedPayment = createNumber("initialExpectedPayment", Long.class);

    public final NumberPath<Long> initialIncomeCommissionAmount = createNumber("initialIncomeCommissionAmount", Long.class);

    public final NumberPath<Integer> installment = createNumber("installment", Integer.class);

    public final NumberPath<Integer> maintenanceCommissionSeq = createNumber("maintenanceCommissionSeq", Integer.class);

    public final NumberPath<Long> paidInsurancePremium = createNumber("paidInsurancePremium", Long.class);

    public final StringPath partnerCompany = createString("partnerCompany");

    public final StringPath paymentDate = createString("paymentDate");

    public final NumberPath<java.math.BigDecimal> paymentRate = createNumber("paymentRate", java.math.BigDecimal.class);

    public final StringPath policyNumber = createString("policyNumber");

    public final StringPath registrar = createString("registrar");

    public final NumberPath<Long> subBranchManagerOv = createNumber("subBranchManagerOv", Long.class);

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final NumberPath<Long> teamLeaderOv = createNumber("teamLeaderOv", Long.class);

    public final NumberPath<Long> unpaidAmount = createNumber("unpaidAmount", Long.class);

    public final NumberPath<Integer> unpaidInstallment = createNumber("unpaidInstallment", Integer.class);

    public QProfitLossAnalysisPaidCommission(String variable) {
        this(ProfitLossAnalysisPaidCommission.class, forVariable(variable), INITS);
    }

    public QProfitLossAnalysisPaidCommission(Path<? extends ProfitLossAnalysisPaidCommission> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QProfitLossAnalysisPaidCommission(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QProfitLossAnalysisPaidCommission(PathMetadata metadata, PathInits inits) {
        this(ProfitLossAnalysisPaidCommission.class, metadata, inits);
    }

    public QProfitLossAnalysisPaidCommission(Class<? extends ProfitLossAnalysisPaidCommission> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.commissionPositionCode = inits.isInitialized("commissionPositionCode") ? new QCommissionPositionCode(forProperty("commissionPositionCode")) : null;
        this.contractMaster = inits.isInitialized("contractMaster") ? new QContractMaster(forProperty("contractMaster"), inits.get("contractMaster")) : null;
    }

}

